# Начальная сборка GCC и G++ для Linux x86_64

**Статус** — предложен к рассмотрению.

**Проект** — `nell/bootstrap`.

**Согласованный объём** — план и все промежуточные профили в одном MR.
Согласованы сборка из `scratch` и использование GNU Mes.
Версии компонентов и границы этапов предложены на рассмотрение.

## Цель и результат

Получить статические GCC и G++ для сборки программ на Linux x86_64 с musl.
В конечный образ входят GNU Binutils, заголовки, стартовые объекты,
статические библиотеки musl и установленный GCC. Ранние компиляторы,
оболочки и вспомогательные программы остаются в промежуточных образах.

## Границы и зависимости

Linux предоставляет интерфейс системных вызовов. В проект не входят ядро,
прошивки, загрузчик, система инициализации, архив Debian и LLVM.
Корневая цель `make bootstrap` по-прежнему собирает окружение Debian.

Загрузка исходников, реестр образов и Kaniko относятся к внешней инфраструктуре.
На этапе получения исходников `wget` передаёт архивы в `tar`. Там же отбираются
файлы Makefile и патчи. В образы на основе `scratch` передаются исходники и результаты
предшествующих этапов. Готовые сценарии `configure` из архивов выпусков входят
в число доверенных исходных материалов. Первый исполняемый файл —
`bootstrap-seeds/POSIX/AMD64/hex0-seed` размером 229 байт.

## Ссылки

- [Правила сборки NELL](../../nell/README.md)
- [Порядок разработки](../internal/documentation.md)
- [Правила ведения планов](../internal/plans.md)
- [Сборка профилей](../../nell/bootstrap/README.md)
- [Исходники Stage0 и ссылки на подмодули](https://github.com/oriansj/stage0-posix/tree/45d90f5955b6907dc6cdea9ebafce558359edcd3)
- [Сценарии и патчи live-bootstrap для выбранной ревизии](https://github.com/fosslinux/live-bootstrap/tree/390b0f2633f1fbcf0da8120fae580df6ab81e178/steps)
- [GNU Mes](https://www.gnu.org/software/mes/)
- [Зависимости GCC](https://gcc.gnu.org/install/prerequisites.html)
- [Выпуски musl](https://musl.libc.org/releases/)
- [Требования к сборке musl](https://git.musl-libc.org/cgit/musl/tree/INSTALL?h=v1.2.5)

## Согласованные решения

NELL определяет зависимости по ссылкам на образы. У каждого профиля есть
образы исходников, зависимостей и результата сборки. Разные проходы получают
отдельные имена, чтобы избежать совпадений между собой и с профилями
дистрибутива. До сборки Bash каждый вызов программы записан в Dockerfile
в форме `RUN [...]`. Каталог и окружение задают `WORKDIR` и `ENV`.
При переносе на x86_64 генератор кода TinyCC, стартовые
объекты и библиотека C должны соблюдать один ABI.

Первые две цифры имени задают порядок сборки от 01 до 39. Для GCC, musl
и TinyCC в имени указана версия, поскольку у них несколько профилей.
Две сборки TinyCC 0.9.27 различаются библиотекой C. Вариант с Mes обеспечивает
статическую линковку и слабые символы для первого make. Вариант с musl
использует её `strtod` при компиляции GCC. Имена профилей Stage0 отражают
названия промежуточных программ.

### Временные инструменты

Архивы распаковываются до начала сборки в `scratch`. M2-Mesoplanet
собирает simple-patch. TinyCC 0.9.26 собирает GNU patch напрямую. Затем
TinyCC 0.9.27 собирает первый GNU make для sed, Coreutils и Bash.
Патчи профиля хранятся в `debian/patches/` и применяются в `03_bin.Dockerfile`.
До сборки GNU patch используется simple-patch с парами `.before` и `.after`.
С профиля 20 применяется GNU patch с файлом `_build.patch`.
Профиль Nyacc загружает собственный архив и запускает генератор таблиц
с помощью GNU Mes. MesCC получает таблицы из Nyacc и шаблон `mescc.scm.in`
из исходного образа GNU Mes. Профили после Bash используют оболочку и make.
Все четыре выпуска GCC
устанавливают заголовки через `install-headers-cp`, поэтому внутри `scratch`
не приходится собирать gzip, tar и bzip2. Первая оболочка Bash использует
синтаксический анализатор из архива выпуска.

| Инструменты | Где используются |
| --- | --- |
| make, patch | GNU patch применяет изменения начиная с TinyCC 0.9.27. Первый make собирает sed, Coreutils и Bash. |
| sh, grep, sed | Настройка musl и Binutils, выполнение сгенерированных правил make. |
| gawk | Настройка Binutils и генерация параметров GCC. Для TinyCC в eval.c нужны целочисленные операнды инкремента и декремента. |
| as, ld, ar, ranlib | Сборка объектных файлов, компоновка программ и создание статических библиотек. |
| nm, objdump, readelf | Проверка символов, секций и релокаций при настройке GCC. |
| cmp, diff | GCC сравнивает параметры multilib через cmp и проверяет вывод ассемблера для .eh_frame через diff -b. Без diff GCC 4.7.4 ошибочно считал ассемблер неисправным. |
| m4 | Сценарий configure GMP проверяет M4 и m4wrap даже с --disable-assembly. |

Из Coreutils собираются 24 программы. В таблице перечислены вызовы,
обнаруженные при локальной сборке или в сценариях. Некоторые вызовы
в `configure` проверяют наличие возможностей. Сам факт вызова ещё
не доказывает, что без программы сборка остановится.

| Программы | Где используются |
| --- | --- |
| basename, cat, chmod, cp, dirname, expr, ln, ls, mkdir, mv, rm, rmdir, sleep, tr | Настройка Binutils и правила make. |
| install, touch | Работа с заголовками Bash, установка оболочки и инструментов сборки. |
| true | При создании первого архива musl make запускает внешнюю программу true в роли RANLIB. |
| echo | При установке GMP правило install-data-hook запускает внешнюю программу через make. |
| env | В GCC 4.7.4 библиотека libcpp запускает depcomp с временными переменными. Вместо заглушки putenv из Mes используется rpl_putenv из Coreutils. |
| od, wc | GMP определяет представление чисел с плавающей точкой и считает байты в выводе M4. |
| sort, tail, uniq | Проверки в configure GCC и libtool, включая проверку символов и сравнение вывода ассемблера. |

Первый GCC собирает полную musl и математические библиотеки.
Следующий GCC собирается как программа на C и предоставляет первый G++.
Затем GCC 9.5.0 обеспечивает поддержку C++14 для сборки GCC 15.2.0 за один проход.
Суффикс `linux-gnu` в именах старых инструментов связан с историческими
сценариями настройки. Все они работают на AMD64 со статической musl.

## Этапы реализации

- [ ] 1. Пересобрать декодер и инструменты Stage0 для AMD64.
- [ ] 2. Собрать GNU Mes, заново получить таблицы Nyacc и собрать библиотеки MesCC.
- [ ] 3. Скомпилировать TinyCC через MesCC, собрать GNU patch, затем TinyCC 0.9.27, GNU make и оболочку.
- [ ] 4. Собрать сокращённую musl, перевести на неё TinyCC, собрать M4 и собрать семь утилит Binutils. Проверить исполняемые файлы ELF.
- [ ] 5. Собрать GCC на C, затем полную musl. Однократно собрать GMP, MPFR и MPC для этой платформы.
- [ ] 6. Получить G++ и затем компилятор C++14. Собрать GCC 15.2.0 с помощью GCC 9.5.0 за один проход. Собрать примеры на C и C++ итоговыми инструментами и проверить, что им не нужен динамический загрузчик.
- [ ] 7. Выполнить [приёмочные проверки NELL](../../nell/README.md#проверка-сборки), включая сравнение SHA-256 двух сборок штатным сборщиком.

### Перечень профилей

Ссылка в имени ведёт к сборке, ссылка в столбце назначения — к обоснованию
в ADR. В последнем столбце учтены как образы исходников, так и готовые
инструменты. Каждый профиль указан среди прямых зависимостей один раз.
Возможность параллельной сборки определяется ссылками в Dockerfile.

| Профиль | Версия или ревизия | Назначение и обоснование | Прямые зависимости |
| --- | --- | --- | --- |
| [01-bs-hex0](../../nell/bootstrap/01-bs-hex0/03_bin.Dockerfile) | `45d90f5955b6` | [Первый исполняемый файл](../../nell/bootstrap/01-bs-hex0/ADR.md) | Нет |
| [02-bs-hex1](../../nell/bootstrap/02-bs-hex1/03_bin.Dockerfile) | `45d90f5955b6` | [Поддержка меток в hex1](../../nell/bootstrap/02-bs-hex1/ADR.md) | `01-bs-hex0` |
| [03-bs-hex2-0](../../nell/bootstrap/03-bs-hex2-0/03_bin.Dockerfile) | `45d90f5955b6` | [Первый компоновщик hex2](../../nell/bootstrap/03-bs-hex2-0/ADR.md) | `01-bs-hex0`, `02-bs-hex1` |
| [04-bs-catm](../../nell/bootstrap/04-bs-catm/03_bin.Dockerfile) | `45d90f5955b6` | [Объединение частей программы без оболочки](../../nell/bootstrap/04-bs-catm/ADR.md) | `01-bs-hex0`, `03-bs-hex2-0` |
| [05-bs-m0](../../nell/bootstrap/05-bs-m0/03_bin.Dockerfile) | `45d90f5955b6` | [Первый макроассемблер](../../nell/bootstrap/05-bs-m0/ADR.md) | `04-bs-catm`, `01-bs-hex0` |
| [06-bs-cc-amd64](../../nell/bootstrap/06-bs-cc-amd64/03_bin.Dockerfile) | `45d90f5955b6` | [Первый переход к исходникам на C](../../nell/bootstrap/06-bs-cc-amd64/ADR.md) | `01-bs-hex0`, `05-bs-m0` |
| [07-bs-m2](../../nell/bootstrap/07-bs-m2/03_bin.Dockerfile) | `45d90f5955b6` | [Компилятор M2 для инструментов Stage0](../../nell/bootstrap/07-bs-m2/ADR.md) | `06-bs-cc-amd64`, `01-bs-hex0` |
| [08-bs-blood-elf-0](../../nell/bootstrap/08-bs-blood-elf-0/03_bin.Dockerfile) | `45d90f5955b6` | [Таблицы символов ELF](../../nell/bootstrap/08-bs-blood-elf-0/ADR.md) | `01-bs-hex0`, `07-bs-m2` |
| [09-bs-m1-0](../../nell/bootstrap/09-bs-m1-0/03_bin.Dockerfile) | `45d90f5955b6` | [Промежуточный макроассемблер M1-0](../../nell/bootstrap/09-bs-m1-0/ADR.md) | `08-bs-blood-elf-0`, `01-bs-hex0` |
| [10-bs-hex2-1](../../nell/bootstrap/10-bs-hex2-1/03_bin.Dockerfile) | `45d90f5955b6` | [Промежуточный компоновщик hex2-1](../../nell/bootstrap/10-bs-hex2-1/ADR.md) | `01-bs-hex0`, `09-bs-m1-0` |
| [11-bs-m1](../../nell/bootstrap/11-bs-m1/03_bin.Dockerfile) | `45d90f5955b6` | [Макроассемблер для полной M2libc](../../nell/bootstrap/11-bs-m1/ADR.md) | `01-bs-hex0`, `10-bs-hex2-1` |
| [12-bs-hex2](../../nell/bootstrap/12-bs-hex2/03_bin.Dockerfile) | `45d90f5955b6` | [Компоновщик для программ Stage0](../../nell/bootstrap/12-bs-hex2/ADR.md) | `01-bs-hex0`, `11-bs-m1` |
| [13-bs-stage0](../../nell/bootstrap/13-bs-stage0/03_bin.Dockerfile) | `45d90f5955b6` | [Инструменты для сборки GNU Mes](../../nell/bootstrap/13-bs-stage0/ADR.md) | `01-bs-hex0`, `12-bs-hex2` |
| [14-bs-simple-patch](../../nell/bootstrap/14-bs-simple-patch/03_bin.Dockerfile) | `1.0` | [Применение поправок до появления GNU patch](../../nell/bootstrap/14-bs-simple-patch/ADR.md) | `13-bs-stage0` |
| [15-bs-mes](../../nell/bootstrap/15-bs-mes/03_bin.Dockerfile) | `0.28` | [Интерпретатор Scheme для MesCC](../../nell/bootstrap/15-bs-mes/ADR.md) | `14-bs-simple-patch` |
| [16-bs-nyacc](../../nell/bootstrap/16-bs-nyacc/03_bin.Dockerfile) | `1.00.2-lb1` | [Синтаксический анализ C в MesCC](../../nell/bootstrap/16-bs-nyacc/ADR.md) | `15-bs-mes` |
| [17-bs-mescc](../../nell/bootstrap/17-bs-mescc/03_bin.Dockerfile) | `0.28` | [Компилятор MesCC и среда выполнения для AMD64](../../nell/bootstrap/17-bs-mescc/ADR.md) | `15-bs-mes`, `16-bs-nyacc` |
| [18-bs-tcc-0.9.26](../../nell/bootstrap/18-bs-tcc-0.9.26/03_bin.Dockerfile) | `0.9.26` | [Первый самокомпилируемый TinyCC](../../nell/bootstrap/18-bs-tcc-0.9.26/ADR.md) | `15-bs-mes`, `17-bs-mescc`, `14-bs-simple-patch` |
| [19-bs-patch](../../nell/bootstrap/19-bs-patch/03_bin.Dockerfile) | `2.5.9` | [Поддержка патчей в формате unified diff](../../nell/bootstrap/19-bs-patch/ADR.md) | `18-bs-tcc-0.9.26` |
| [20-bs-tcc-0.9.27-mes](../../nell/bootstrap/20-bs-tcc-0.9.27-mes/03_bin.Dockerfile) | `0.9.27` | [TinyCC с библиотекой C из Mes](../../nell/bootstrap/20-bs-tcc-0.9.27-mes/ADR.md) | `15-bs-mes`, `14-bs-simple-patch`, `19-bs-patch` |
| [21-bs-make](../../nell/bootstrap/21-bs-make/03_bin.Dockerfile) | `3.82` | [Первый GNU make](../../nell/bootstrap/21-bs-make/ADR.md) | `20-bs-tcc-0.9.27-mes` |
| [22-bs-sed](../../nell/bootstrap/22-bs-sed/03_bin.Dockerfile) | `4.0.9` | [Потоковая обработка текста в configure](../../nell/bootstrap/22-bs-sed/ADR.md) | `21-bs-make`, `14-bs-simple-patch` |
| [23-bs-coreutils](../../nell/bootstrap/23-bs-coreutils/03_bin.Dockerfile) | `5.0` | [Внешние команды для make и configure](../../nell/bootstrap/23-bs-coreutils/ADR.md) | `22-bs-sed`, `14-bs-simple-patch` |
| [24-bs-bash](../../nell/bootstrap/24-bs-bash/03_bin.Dockerfile) | `2.05b` | [Оболочка для configure и Makefile](../../nell/bootstrap/24-bs-bash/ADR.md) | `23-bs-coreutils`, `14-bs-simple-patch` |
| [25-bs-grep](../../nell/bootstrap/25-bs-grep/03_bin.Dockerfile) | `2.4` | [Поиск строк в проверках configure](../../nell/bootstrap/25-bs-grep/ADR.md) | `24-bs-bash`, `14-bs-simple-patch` |
| [26-bs-gawk](../../nell/bootstrap/26-bs-gawk/03_bin.Dockerfile) | `3.0.4` | [Обработка параметров GCC средствами awk](../../nell/bootstrap/26-bs-gawk/ADR.md) | `25-bs-grep`, `14-bs-simple-patch` |
| [27-bs-diffutils](../../nell/bootstrap/27-bs-diffutils/03_bin.Dockerfile) | `2.7` | [Проверки при настройке GCC](../../nell/bootstrap/27-bs-diffutils/ADR.md) | `26-bs-gawk`, `14-bs-simple-patch` |
| [28-bs-musl-1.1.24](../../nell/bootstrap/28-bs-musl-1.1.24/03_bin.Dockerfile) | `1.1.24` | [Промежуточная библиотека musl для TinyCC](../../nell/bootstrap/28-bs-musl-1.1.24/ADR.md) | `27-bs-diffutils`, `14-bs-simple-patch` |
| [29-bs-tcc-0.9.27-musl](../../nell/bootstrap/29-bs-tcc-0.9.27-musl/03_bin.Dockerfile) | `0.9.27` | [Пересборка самого TinyCC с musl](../../nell/bootstrap/29-bs-tcc-0.9.27-musl/ADR.md) | `28-bs-musl-1.1.24`, `20-bs-tcc-0.9.27-mes` |
| [30-bs-m4](../../nell/bootstrap/30-bs-m4/03_bin.Dockerfile) | `1.4.7` | [Макропроцессор для GMP](../../nell/bootstrap/30-bs-m4/ADR.md) | `14-bs-simple-patch`, `29-bs-tcc-0.9.27-musl` |
| [31-bs-binutils](../../nell/bootstrap/31-bs-binutils/03_bin.Dockerfile) | `2.30` | [Ассемблер и компоновщик GNU для GCC](../../nell/bootstrap/31-bs-binutils/ADR.md) | `30-bs-m4` |
| [32-bs-gcc-4.0.4](../../nell/bootstrap/32-bs-gcc-4.0.4/03_bin.Dockerfile) | `4.0.4` | [Первый GCC на C](../../nell/bootstrap/32-bs-gcc-4.0.4/ADR.md) | `31-bs-binutils`, `30-bs-m4` |
| [33-bs-musl-1.2.5](../../nell/bootstrap/33-bs-musl-1.2.5/03_bin.Dockerfile) | `1.2.5` | [Полная статическая musl для конечного компилятора](../../nell/bootstrap/33-bs-musl-1.2.5/ADR.md) | `32-bs-gcc-4.0.4` |
| [34-bs-gmp](../../nell/bootstrap/34-bs-gmp/03_bin.Dockerfile) | `6.2.1` | [Целочисленная арифметика для GCC и MPFR](../../nell/bootstrap/34-bs-gmp/ADR.md) | `32-bs-gcc-4.0.4`, `33-bs-musl-1.2.5` |
| [35-bs-mpfr](../../nell/bootstrap/35-bs-mpfr/03_bin.Dockerfile) | `4.1.0` | [Вещественная арифметика для GCC и MPC](../../nell/bootstrap/35-bs-mpfr/ADR.md) | `34-bs-gmp` |
| [36-bs-mpc](../../nell/bootstrap/36-bs-mpc/03_bin.Dockerfile) | `1.2.1` | [Комплексная арифметика для GCC](../../nell/bootstrap/36-bs-mpc/ADR.md) | `35-bs-mpfr` |
| [37-bs-gcc-4.7.4](../../nell/bootstrap/37-bs-gcc-4.7.4/03_bin.Dockerfile) | `4.7.4` | [Первый G++ с помощью компилятора C](../../nell/bootstrap/37-bs-gcc-4.7.4/ADR.md) | `31-bs-binutils`, `36-bs-mpc`, `14-bs-simple-patch` |
| [38-bs-gcc-9.5.0](../../nell/bootstrap/38-bs-gcc-9.5.0/03_bin.Dockerfile) | `9.5.0` | [Переход к C++14 для сборки GCC 15](../../nell/bootstrap/38-bs-gcc-9.5.0/ADR.md) | `37-bs-gcc-4.7.4` |
| [39-bs-gcc-15.2.0](../../nell/bootstrap/39-bs-gcc-15.2.0/03_bin.Dockerfile) | `15.2.0` | [Итоговый GCC и G++ для Linux x86_64 с musl](../../nell/bootstrap/39-bs-gcc-15.2.0/ADR.md) | `31-bs-binutils`, `38-bs-gcc-9.5.0`, `33-bs-musl-1.2.5` |

## Проверка

Результаты получены локально на разных ревизиях MR.

| Проверка | Ожидаемый результат | Фактический результат |
| --- | --- | --- |
| Регистрация в Makefile и разрешение зависимостей | Доступны все профили с согласованными версиями | Проверены 39 целей. В графе 69 прямых связей и 38 предшественников `39-bs-gcc-15.2.0`. После нумерации сверены списки зависимостей всех целей. |
| Stage0 в отдельном чистом chroot x86_64 для каждого профиля | На входе из исполняемых файлов только декодер | Инструменты AMD64 собраны из локальных архивов с применением команд распаковки из этапа получения исходников. |
| Mes и Nyacc | Заново получить таблицы синтаксического анализа | В chroot созданы восемь файлов Nyacc. |
| MesCC | Получить версию и архитектуру из GNU Mes | Без патча запуск прерывается на неопределённой %arch. С сокращённым патчем MesCC сообщил версию 0.28. Пересобранные библиотеки совпали с предыдущими. |
| Перенос на AMD64 | TinyCC собирается и компилирует сам себя | MesCC собрал TinyCC. Для перехода на библиотеку C из Mes оставлена одна пересборка TinyCC 0.9.26. |
| Прямой запуск команд в chroot | Собрать инструменты до Bash без оболочки | Собраны Stage0, simple-patch и GNU Mes. Для проверки последующих команд взяты готовые таблицы Nyacc, объекты MesCC и первый tcc-mes из предыдущей сборки. После одной пересборки TinyCC получены инструменты до Bash включительно. |
| Первая оболочка | Выполнение команд и конвейеров | Bash собран с анализатором из архива выпуска. Конвейер выполнен без yacc. |
| Статическая musl и инструменты GNU | Собрать программу и запустить инструменты | С сокращённой musl скомпонована программа на C. В chroot запущены GNU M4, as и ld. |
| Первый GCC | Собрать и запустить статическую программу на C | GCC 4.0.4 собран после исправления генерации параметров, статической среды выполнения и установки заголовков. Программа AMD64 запущена в chroot. |
| Полная musl | Собрать статические библиотеки и заголовки с помощью GCC | GCC 4.0.4 собрал musl 1.2.5 и статический пример с printf. Пример также скомпонован с начальной библиотекой после добавления функции TinyCC для переменного числа аргументов. |
| Binutils 2.30 | Проверить состав и статическую компоновку | В chroot получены семь статических программ для x86_64 общим размером 16,0 МиБ. С их помощью GCC 4.0.4 собрал программу на C со статическим архивом. Программа вернула ожидаемый результат 42. |
| Временные утилиты | Определить потребителей и исключить лишние сборки | В chroot отслеживались обращения к файлам в каталогах инструментов. Stage0 пересобран без get_machine, wrap и replace. Binutils собран без настройки gprof и intl. Без true прерывалась сборка musl, без echo — установка GMP. GCC 4.0.4 установил заголовки через cp и собрал статическую программу на C без tar. |
| Настройка GCC 4.7.4 | Проверить ассемблер и определение зависимостей libcpp | Без diff проверка ассемблера возвращала buggy, с diff — yes. После замены putenv в Coreutils библиотека libcpp выбрала gcc3. Исправленный awk сгенерировал TARGET_USE_FANCY_MATH_387. Полная сборка C++ не проверена. |
| Математические библиотеки | Скомпилировать и скомпоновать временными инструментами | MPFR определила оба формата чисел с плавающей точкой AMD64 без переопределения значений кеша. Статическая программа с MPC подтвердила равенство (3 + 4i)² = −7 + 24i. При статической установке Libtool выдал предупреждения об ldconfig, установка завершилась. |
| Перенос GNU patch | Собрать patch до make и применить изменения TinyCC 0.9.27 | В chroot TinyCC 0.9.26 собрал GNU patch 2.5.9. После применения _build.patch все девять файлов совпали с результатом прежних правок. Собраны TinyCC 0.9.27, make, sed, Coreutils и Bash. |
| Применение патчей | Патчи применяются к выбранным исходникам | Проверено применение локальных патчей через simple-patch и GNU patch, в том числе для всех четырёх выпусков GCC. |
| GCC 15.2.0 за один проход | Исключить повторную сборку и сравнение | Локально выполнен configure с системным компилятором и ранее собранными GMP, MPFR и MPC. В сгенерированном Makefile цель all вызывает all-host и all-target. Полная сборка не выполнялась. |
| Сборка OCI и воспроизводимость | Все этапы прошли приёмку | Не выполнялась. Локальные проверки проходили в chroot без частного реестра и Kaniko. |

## Решения и связанные ADR

[ADR-0001](../adr/0001-bootstrap.md) определяет границы исключения для
`scratch` и перечень доверенных входных данных.

## Отложенные работы

Для последующей сборки glibc нужны компилятор с целевой платформой GNU,
заголовки Linux UAPI и собственные инструменты сборки. Такой компилятор
можно собрать полученным GCC с musl. Переход на glibc, Python и упаковка
для дистрибутива остаются за пределами этого плана.

## Состояние работ

Профили переданы на рассмотрение. Сборка GCC 4.7.4 завершена частично.
Сборки GCC 9.5.0 и 15.2.0 и две независимые сборки в Kaniko
ещё не проверены. Сквозная приёмка не проводилась.
