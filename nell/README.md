# Правила сборки `nell`

## Общие правила

- Архитектура: `x86_64`.
- Все зависимости линкуются статически, кроме `libc`.
- Тесты отключаются и не запускаются.
- Документация не собирается либо удаляется из конечного образа.
- Debian packaging используется как референс для build-зависимостей и флагов сборки. Пути установки из Debian не копируются.
- Финальный образ строится `FROM scratch` и содержит только необходимые артефакты в `/target`.
- Нестандартные и принципиальные решения конкретного проекта фиксируются в `ADR.md`.

## Структура сборки

Каждый проект состоит из:

```text
nell/<section>/<project>/
├── 01_src.Dockerfile
├── 02_dep.Dockerfile
├── 03_bin.Dockerfile
├── ADR.md
└── debian/control
```

### `01_src.Dockerfile`

Получает исходники указанной версии из официального upstream и помещает их в `/src`.

Для архивов используется потоковая загрузка через `wget` с тремя попытками,
выводом ошибок в файл и показом ошибки при неудачной распаковке:

```dockerfile
ARG VERSION=1.0.0

RUN mkdir -p /src/project && \
    wget --tries=3 -nv -O- "https://example.org/project-${VERSION}.tar.gz" 2>/tmp/project-wget.err | \
    tar -xzf - -C /src/project --strip-components=1 || { cat /tmp/project-wget.err >&2; exit 1; }
```

Для исходников из Git (в том числе GitHub) используется `git clone` с
`-q --single-branch --branch --depth 1`, с явным указанием версии и каталога:

```dockerfile
ARG VERSION=1.0.0

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/owner/project.git /src/project
```

Префикс `v` в имени тега используется только если он принят у конкретного
upstream; в остальных случаях указывается `"${VERSION}"`.

Во всех Dockerfile профиля указывается `ARG NAME` с именем проекта
по умолчанию. При сборке через `make <project>` аргумент передаётся из
имени цели. В `FROM` он подставляется в имя собственных образов проекта.

`REGISTRY` в Makefile задаёт единый хост и порт реестра для образов
NELL. `AUTHORS` задаёт значение метки `org.opencontainers.image.authors`.
При прямой сборке Dockerfile используются значения по умолчанию из `ARG`.

### `02_dep.Dockerfile`

Все аргументы, используемые в `FROM` (включая версии зависимостей),
объявляются **до первого `FROM`**. `ARG`, объявленный внутри стадии,
не доступен для подстановки в `FROM` следующих стадий. Например:

```dockerfile
ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=example
ARG VERSION=1.0.0
ARG ZLIB_VERSION=1.3.1

FROM ${REGISTRY}/src/lib/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/get/dep:latest AS build
```

При необходимости использовать аргумент в инструкциях конкретной стадии
его повторно объявляют через `ARG NAME` после соответствующего `FROM`.

При переходе основного профиля на [общее сборочное окружение](../doc/adr/0002-build-environment.md)
формировать `02_dep` из `scratch`. Копировать исходники из `src` и необходимые
зависимости из основных `bin`-образов NELL. Сборочное окружение подключать
только в `03_bin`, чтобы его смена не требовала пересборки `dep`.

Для профилей, которые ещё используют `get/dep`, устанавливать зависимости
из `debian/control` через `mk-build-deps`.

Для библиотечных зависимостей приоритет имеют существующие профили `nell`:
библиотеки из них берутся из соответствующих `bin`-образов. Если профиля
библиотеки в `nell` нет, Debian build-зависимость доступна только в `get/dep`.

### `debian/control` и учёт встроенных зависимостей

В `Static-Built-Using` перечисляют статически встроенные зависимости
по именам исходных пакетов. Строгое равенство `source-package (= version)`
указывают только для библиотек, которые копируют из `bin`-образа другого
профиля NELL. Версию берут из тега этого образа.

Для библиотек из Debian и библиотек, собранных из исходников внутри
текущего профиля, строгое равенство не используют. Это правило действует
и при фиксированной версии исходного архива.

### `03_bin.Dockerfile`

Компилирует проект и устанавливает результат в `/src/target`.

В переведённых профилях использовать готовое окружение напрямую,
как в [Findutils](utils/findutils/03_bin.Dockerfile).

```dockerfile
FROM ${REGISTRY}/dep/utils/${NAME}:${VERSION} AS dep_image
FROM ${REGISTRY}/distro/build:latest AS build

COPY --from=dep_image /src/ /src/
```

[Образ окружения](distro/build.Dockerfile) разворачивает `/target/` выбранного
дистрибутива в корень, задаёт `PATH`, `LC_ALL` и `CONFIG_SHELL`, создаёт
`/tmp` и `/src`. Эти действия выполняются один раз при подготовке окружения.

Цель `bootstrap-1-chain` формирует окружение из готового `bootstrap-1`
и публикует его как `distro/build:latest` через `skopeo copy`, в том числе
при попадании `bootstrap-1` в кеш.
После комплектования и проверки `bootstrap-2` его цепочка должна так же
обновлять этот тег. Пока в пробном образе только Findutils, переключение
на него отключено.

Если проект предоставляет библиотеки, на этапе `03_bin.Dockerfile` необходимо
собрать и установить **оба варианта библиотек: статические (`.a`) и
динамические (`.so`)**. Наличие только одного варианта не соответствует
правилам сборки `nell`.

**Все библиотеки (`.a` и `.so`) обязательно собирать с position-independent code (`-fPIC`).**
Статические архивы должны быть пригодны для включения в разделяемые библиотеки;
наличия PIC только у объектов, используемых для `.so`, недостаточно.
Для сборок на GCC обычно задаётся `CFLAGS="-O2 -fPIC"` (для C++ также
`CXXFLAGS`), с проверкой, что флаг применяется и к объектам статических архивов.

При линковке сторонние библиотеки переключаются в static mode, а `libc` остаётся динамической, например:

```text
-Wl,-Bstatic -lcrypto -lz -lzstd -Wl,-Bdynamic
```

После установки из `/src/target` удаляются документация и прочие ненужные runtime-файлы.

Финальный stage:

```dockerfile
FROM scratch AS bundle
COPY --from=build /src/target/ /target/
```

## Генерация Debian-пакетов (`04_deb.Dockerfile`)

Поле `Maintainer` в `debian/control` использует подстановку
`${nell:Authors}`. Этап `04_deb` передаёт значение `AUTHORS` через
`dh_gencontrol -- "-Vnell:Authors=${AUTHORS}"`.

Для проектов с Debian-пакетами **стандартное правило** — хранить
`debian/changelog` в репозитории с маркером `@VERSION@` вместо
upstream-версии. Debian-ревизия (`-1`, `-2` и т. д.), описание
изменений, дата и сопровождающий остаются в самом changelog.

Пример `debian/changelog`:

```text
example (@VERSION@-1) unstable; urgency=medium

  * Initial NELL packaging.

 -- badsysadm <me@badsysadm.com>  Sun, 15 Nov 2026 00:00:00 +0000
```

В `04_deb.Dockerfile`, непосредственно после `COPY debian ./debian/`,
до любых вызовов `dpkg-parsechangelog`, `dch`, `dh_*`, `dpkg-vexgen`
или других инструментов, читающих changelog, выполняется:

```dockerfile
ARG VERSION
WORKDIR /src
COPY debian ./debian/
RUN sed -i "1s/@VERSION@/${VERSION}/" debian/changelog
```

`VERSION` передаётся через существующий аргумент сборки Dockerfile.
Например, при `VERSION=1.22.22` запись `@VERSION@-1` превращается
в `1.22.22-1`. Для новой Debian-ревизии меняют только суффикс в
changelog: `@VERSION@-2`. Нельзя дублировать upstream-версию в
changelog или генерировать новую запись через `dch --create` вместо
подстановки. В готовый `.deb` и экспортируемый changelog попадает
уже подставленная версия.

До подстановки `@VERSION@` не является корректной Debian-версией:
любые проверки и генераторы метаданных, требующие `debian/changelog`,
должны исполняться после этой команды.

## Добавление проекта в Makefile

Проект необходимо добавить в соответствующую `section`:

```make
gnupg openssl krb5: section = security
```

и задать версию:

```make
krb5: version ?= 1.22.2
```

Имя target должно совпадать с каталогом:

```text
krb5 -> nell/security/krb5/
```

После этого проект должен собираться командой:

```bash
make krb5
```

## Проверка сборки

Перед признанием сборки готовой проверить:

- проект собирается через `make <project>`;
- тесты не собираются/не запускаются;
- документация отсутствует в `/target`;
- сторонние зависимости залинкованы статически;
- `libc` остаётся динамической;
- в `/target` нет build-файлов и других лишних артефактов;
- две последовательные сборки дают одинаковые SHA-256.
