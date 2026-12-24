# Envoy для Istio

На первом этапе отдельно собирается `libbssl-compat.a` для Linux x86_64.
В архив входят обёртки Envoy, OpenSSL и встроенный провайдер ГОСТ.
Цель `make envoy` пока не зарегистрирована. См. [план](../../../doc/plans/envoy.md)
и [решение по линковке](ADR.md).

## Ручное извлечение графа

Из корня репозитория docker на Linux x86_64 выполните следующие команды.

```bash
profile=nell/www/envoy
docker build -f "$profile/build/manifest.Dockerfile" -t nell-envoy-manifest "$profile"
mkdir -p "$PWD/envoy-output"
docker run --rm --user "$(id -u):$(id -g)" \
    -v "$PWD/envoy-output:/out" nell-envoy-manifest \
    --proxy 83e1e71eef864c54324fc507b0364bd5879f2d24 \
    --envoy v1.36.6 --config release
```

Результат появится в `envoy-output/manifest.json`. Монтируйте каталог,
чтобы готовый файл можно было заменить атомарно. Образу нужен доступ
к GitHub и источникам внешних зависимостей Bazel. Локальный реестр NELL
не используется. Контейнер выполняет анализ без компиляции Envoy.

Для обновления измените аргументы запуска. Ревизии TLS задаются через
`--envoy-openssl`, `--openssl`, `--gost` и `--libprov`. Значения по умолчанию
лежат в `PROJECTS` в [extract.py](build/extract.py). При изменении
исходников скрипта, патчей или версии Bazel пересоберите образ.
Версию Bazel задаёт `--build-arg BAZEL_VERSION=7.7.1` при сборке образа.
При изменении ветки OpenSSL сопоставьте с ней серию патчей в `patch_tls`.
Обновляйте `TLS_SCRIPT` вместе с инструкцией статической сборки ниже.

Скрипт подготавливает временные деревья исходников, регистрирует
`@bssl-compat` в корневом WORKSPACE Istio и перенаправляет обе TLS-цели
Envoy. Параметр `boringssl=fips` из `openssl/bazelrc` участвует в отборе
целей и не означает сертификацию сборки. В манифест попадает только
граф входов действия `CppLink` для `//:envoy`.

В формате 1 индексы начинаются с нуля. `root` указывает на элемент
`actions`. Через `inputDepSetIds` откройте группы в `inputSets`, рекурсивно
обойдите `sets` и прочитайте ссылки `files` на таблицу файлов.
Поле `producer` указывает на действие, создавшее файл. Листья без него
являются исходными входами, кроме двух файлов статуса сборки с признаком
`workspaceStatus`. Для них на верхнем уровне задана команда Istio. Исходники и заголовки представлены путями
относительно корня выполнения. `external/` содержит внешние репозитории,
`out/` — результаты действий. Для линковки используйте порядок
`arguments`, включая повторы. `paramFiles` сохраняет отдельные списки
аргументов файлов параметров. Повторно добавлять их к уже раскрытой
команде нельзя. Поле `platform` разделяет инструменты хоста и целевой код.
Сравните новый результат с исходным графом до переноса в `build/manifest.json`.

## Исходники

Используйте чистый рабочий каталог вне Git-репозитория. Разместите
в нём следующие исходники и задайте `PROFILE` равным абсолютному пути
к каталогу `nell/www/envoy` в репозитории docker.

| Каталог | Исходники |
| --- | --- |
| `openssl` | [OpenSSL 3.5.10](https://github.com/openssl/openssl/tree/openssl-3.5.10) |
| `gost` | [gost-engine 3fb9735](https://github.com/gost-engine/engine/tree/3fb9735ddb8177c473bfba330db291400a6a851d) |
| `gost/libprov` | [Подмодуль libprov d5d381f](https://github.com/provider-corner/libprov/tree/d5d381f71c90fe0c91f861784b715b189554f1f2) |
| `envoy-openssl` | [Envoy OpenSSL 57a9028](https://github.com/envoyproxy/envoy-openssl/tree/57a90284750b517d00643435da9a29b3725d9065) |

Нужны GCC и G++, GNU binutils, Perl, Git, Make, CMake, Ninja, Bash,
gawk, patch, flock и заголовки и библиотеки LLVM и Clang для генератора
`prefixer`. В локальной сборке использованы GCC 14 и LLVM/Clang 19.

## Подготовка

Запускайте блоки в одном сеансе Bash из рабочего каталога.
Патчи OpenSSL применяются из родительского каталога в порядке,
заданном [gost-engine](https://github.com/gost-engine/engine/blob/3fb9735ddb8177c473bfba330db291400a6a851d/.github/before_script.sh#L21-L29).

```bash
set -eu
root=$PWD
for change in tls1.3 tls1.3-sigalg-of-key tls1.2 asn1_item_verify_ctx x509_sig_info_init; do
    git apply "gost/patches/openssl-${change}-3.5.patch"
done
git apply gost/patches/pkcs12/openssl-pkcs12-provider-pbe-3.5.patch
git -C gost apply "$PROFILE/patches/gost-provider.patch"
git -C envoy-openssl apply "$PROFILE/patches/_build.patch"
```

## Сборка

```bash
(
    cd openssl
    ./config no-shared no-tests no-docs --prefix="$root/local"
    make -j"$(nproc)" build_libs
)

options=(
    -G Ninja
    -DCMAKE_POSITION_INDEPENDENT_CODE=ON
    -DOPENSSL_ROOT_DIR="$root/openssl"
    -DOPENSSL_INCLUDE_DIR="$root/openssl/include"
    -DOPENSSL_SSL_LIBRARY="$root/openssl/libssl.a"
    -DOPENSSL_CRYPTO_LIBRARY="$root/openssl/libcrypto.a"
)
cmake -S gost -B build-gost "${options[@]}" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_SKIP_INSTALL_RULES=ON \
    -DOPENSSL_ENGINES_DIR=lib/engines-3 -DGOST_BUILD_ENGINE=OFF
ninja -C build-gost lib_gost_prov

cmake -S envoy-openssl/bssl-compat -B build-compat "${options[@]}" \
    -DGOST_BUILD_DIR="$root/build-gost" -DBUILD_TESTING=OFF
ninja -C build-compat bssl-compat
```

По умолчанию CMake собирает `prefixer` из пропатченных исходников.
Если он уже собран из этих же исходников, добавьте к последнему вызову
CMake `-DPREFIXER_EXECUTABLE=/полный/путь/к/prefixer`. В локальной проверке
использован этот вариант.

Для потребителей нужны каталоги заголовков `envoy-openssl/bssl-compat/include`,
`build-compat/include`, `build-compat/source` и архив
`build-compat/libbssl-compat.a`. Повторно подключать исходные архивы
OpenSSL и провайдера к потребителю не требуется.
