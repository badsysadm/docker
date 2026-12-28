# Envoy для Istio — план разработки

**Status:** Active
**Project:** `nell/www/envoy`
**Scope approved:** 2026-12-24, этап 1 в PR #106.

## Purpose and deliverables

Подготовить профиль NELL для сборки Envoy 1.36.6 с расширениями Istio
под Linux x86_64 с GCC. Для TLS в Envoy использовать OpenSSL из NELL
с поддержкой алгоритмов ГОСТ. Штатная сборка `make envoy` должна получать
исполняемый файл и Debian-пакет без запуска Bazel.

Вместе с профилем хранить инструменты ручного обновления графа,
версионируемый манифест и инструкцию для сопровождающего.

## Exclusions and dependencies

Исходная точка сравнения — цель `//:envoy` проекта `istio/proxy` 1.28.6.
Его `WORKSPACE` закрепляет ревизию Envoy
`34b529a7e79b693f20b61f3a327e66a8e0200607`. Для исходного графа сравнения
использованы тег Envoy `v1.36.6`, GCC вместо штатного Clang и Bazel 7.7.1.
Получены граф и команда линковки с BoringSSL. Сборка самого Envoy
с OpenSSL, поддержка ГОСТ в прокси и совместимость с Istio пока не проверены.

Сборка control plane, pilot-agent, контейнеров Istio и развёртывание
кластера за рамками плана. Автоматический запуск обновления по расписанию
не требуется.

## References

- [Контракт NELL](../../nell/README.md), [Makefile](../../Makefile) и [правила сборки](../../mk/core.mk)
- [Порядок разработки](../internal/documentation.md), [планы](../internal/plans.md) и [ADR](../internal/adr.md)
- [Интеграция OpenSSL для Envoy 1.36](https://github.com/envoyproxy/envoy-openssl/tree/release/v1.36), [слой bssl-compat](https://github.com/envoyproxy/envoy-openssl/tree/release/v1.36/bssl-compat) и [регистрация в WORKSPACE](https://github.com/envoyproxy/envoy-openssl/blob/release/v1.36/WORKSPACE)
- [Загрузка OpenSSL в bssl-compat](https://github.com/envoyproxy/envoy-openssl/blob/release/v1.36/bssl-compat/source/ossl_dlopen.c) и [ограничения QUIC и HTTP/3](https://github.com/envoyproxy/envoy-openssl/blob/release/v1.36/openssl/bazelrc)
- [Профиль OpenSSL NELL](../../nell/security/openssl/03_bin.Dockerfile), [его ADR](../../nell/security/openssl/ADR.md) и [выбор TLS-библиотеки в Envoy](https://github.com/envoyproxy/envoy/blob/v1.36.6/bazel/BUILD)
- [Пример подготовки зависимостей C++](../../nell/dev/cmake/02_dep.Dockerfile) и [сборки](../../nell/dev/cmake/03_bin.Dockerfile)
- [Envoy 1.36.6 — сборка](https://github.com/envoyproxy/envoy/blob/v1.36.6/bazel/README.md) и [точка входа](https://github.com/envoyproxy/envoy/blob/v1.36.6/source/exe/BUILD)
- [Ревизия прокси в Istio](https://github.com/istio/istio/blob/1.28.6/istio.deps), [WORKSPACE](https://github.com/istio/proxy/blob/1.28.6/WORKSPACE), [BUILD](https://github.com/istio/proxy/blob/1.28.6/BUILD) и [набор расширений](https://github.com/istio/proxy/blob/1.28.6/bazel/extension_config/extensions_build_config.bzl)

## Agreed design

Разделить ручное обновление и штатную сборку. Предлагаемое размещение
относительно `nell/www/envoy/`:

| Файл | Назначение |
| --- | --- |
| `manifest.Dockerfile` | Отдельное окружение с Bazel для ручного запуска извлечения графа вне цепочки `make envoy` |
| `build/extract.py` | Получение и разбор машиночитаемого вывода `bazel aquery` |
| `build/manifest.json` | Проверяемое описание входов, действий и связей между ними |
| `build/generate.py` | Преобразование манифеста в `build.ninja` без Bazel |
| `README.md` | Инструкция по изменению профиля и обновлению манифеста |
| `ADR.md` | Обоснование архитектуры и полный перечень фактических исключений с последствиями |

Использовать готовую интеграцию из `envoyproxy/envoy-openssl` ветки
`release/v1.36`. Слой `bssl-compat` реализует необходимый Envoy API
BoringSSL поверх OpenSSL. Учесть также изменения исходников Envoy
и конфигурации сборки из этой ветки. Разработка собственного слоя
совместимости за рамками плана.

Целевой манифест извлекать для `//:envoy` из `istio/proxy` с подключённым
`bssl-compat`. При генерации Ninja сохранить связь с OpenSSL из NELL.
Сертификаты ГОСТ должны поддерживаться везде, где Envoy использует
сертификаты, включая проверку цепочек доверия, клиентскую и серверную
аутентификацию, входящий и исходящий TLS, mTLS и каналы связи с Istio.
Требование распространяется на сертификаты из файлов и через SDS.

Сохранить V8, Intel QAT, Intel CryptoMB, Intel DLB, LuaJIT, TCMalloc,
Datadog и SkyWalking. Системным аллокатором TCMalloc не заменять.
Ограничения QUIC и HTTP/3 указаны в ADR.

## Implementation stages

- [x] 1. До подготовки целевого манифеста проверить возможность статической
  сборки `bssl-compat` с OpenSSL 3.5.10 и провайдером ГОСТ.
  Использовать закреплённую ниже ревизию `envoy-openssl` для Envoy 1.36.6.
  В ветке `release/v1.36` слой совместимости загружает `libssl.so` и
  `libcrypto.so` через `dlopen()`. Определить, как связать их статически,
  устранить конфликты символов и зарегистрировать встроенный провайдер
  ГОСТ без загрузки модуля из файла. Обеспечить поддержку сертификатов
  ГОСТ во всех перечисленных выше сценариях. Проверить совместимость с gRPC.
  Выяснить, какие части QUICHE остаются нужны при отключённых QUIC и HTTP/3. Зафиксировать
  решение и ограничения в ADR. Если требуется исключение из контракта
  NELL, согласовать его до реализации.
- [x] 2. Согласовать исходный состав прокси. Сопоставить граф
  Istio с профилями NELL, доступными версиями и лицензиями. Разделить
  инструменты, генераторы, библиотеки и расширения. Указать источники
  недостающих зависимостей. Для каждой зависимости перечислить патчи
  и преобразования исходников из правил Bazel в порядке их применения.
  Отметить, какие из них уже учтены в профилях NELL.
- [x] 3. Подготовить `manifest.Dockerfile` и `build/extract.py`.
  Перенести в корневой `WORKSPACE` Istio Proxy для извлечения графа регистрацию `bssl-compat`
  и применить настройки OpenSSL из выбранной ревизии. Записать в манифест
  ревизии источников и параметры выбора TLS-библиотеки.
  Ручной запуск с заданными ревизиями и конфигурацией выгружает манифест
  в каталог на хосте. От корневого действия линковки проследить входы
  до производителей файлов. Разделить действия для инструментов и для
  целевой платформы. Сохранить исходники, команды, флаги, окружение,
  заголовки, определения, выходы, содержимое файлов параметров и порядок
  линковки. Устранить привязку к локальным путям и кешу Bazel.
- [ ] 4. Сравнить исходный и предлагаемый графы. Проверить ветки ALPN,
  Istio Stats, Peer Metadata, Metadata Exchange и Workload Discovery.
  Согласовать полный перечень исключений до их применения. Внести в ADR
  все принятые исключения, включая выявленные дополнительно, причины,
  транзитивные последствия и утраченные возможности. Отдельно указать
  ограничение QUIC и HTTP/3 в сборке с OpenSSL. Сохранить итоговый
  `build/manifest.json` в Git.
- [ ] 5. Реализовать `build/generate.py`. Воспроизвести генерацию
  Protobuf, PGV, gRPC, CEL и прочих требуемых исходников, подготовку
  внешних библиотек и линковку. Сохранить порядок архивов и границы
  `--whole-archive` для регистрации расширений. Неизвестное обязательное
  действие должно останавливать генерацию с указанием цели.
  Воспроизвести генерацию сведений о сборке из закреплённых версий
  и ревизий Envoy и Istio Proxy без привязки ко времени запуска.
- [ ] 6. Зарегистрировать профиль в Makefile. В `01_src` получить
  закреплённые исходники Envoy, Istio Proxy и интеграции OpenSSL,
  в `02_dep` подготовить зависимости, патчи и `build.ninja`,
  в `03_bin` собрать и установить Envoy через Ninja без сети.
  В `04_deb` сформировать пакет. Для `Static-Built-Using` сопоставить
  все статически включённые прямые и транзитивные зависимости с именами
  исходных пакетов и фактически использованными версиями.
- [ ] 7. В README профиля привести точные команды сборки образа
  обновления, ручного запуска с каталогом вывода и обычной сборки.
  Описать, где менять версии, расширения, патчи и правила генерации,
  когда повторять извлечение, как проверить diff и какие файлы обновлять
  вместе. Описать подбор ревизии `envoy-openssl` при смене Envoy,
  обновление `bssl-compat`, OpenSSL и реализации ГОСТ, их настройку
  и проверку через Envoy. Разобрать обновление версии и изменение состава расширений.
- [ ] 8. Выполнить согласованные проверки и записать результаты ниже.

### Этап 1 — результаты на 2026-12-24

- [x] Закреплена [ревизия envoy-openssl](https://github.com/envoyproxy/envoy-openssl/commit/57a90284750b517d00643435da9a29b3725d9065)
  `57a90284750b517d00643435da9a29b3725d9065`. Она включает коммит
  релиза Envoy `31608367a7f5f7e4ec627f4dac396577f2322fdc`.
  Сравнение с `v1.36.6` выявило изменения в 17 файлах под `source/`,
  включая TLS, валидатор и TLS Inspector. Для сборки требуется также
  учесть изменения в `bazel/`, `WORKSPACE`, `openssl/` и `bssl-compat/`.
- [x] Прослежена привязка gRPC. В `bazel/grpc.patch` цели `libssl` и
  `libcrypto` направлены через `bazel/BUILD` в `bssl-compat`.
  В `source/common/http/http2/BUILD` остаются зависимости QUICHE
  `http2_adapter` и `http2_hpack_decoder_hpack_decoder_lib`.
- [x] В отдельном локальном примере с GCC 14 проверены статические
  архивы upstream OpenSSL 3.6.5, объекты провайдера из
  [gost-engine](https://github.com/gost-engine/engine/tree/3fb9735ddb8177c473bfba330db291400a6a851d)
  и [libprov](https://github.com/provider-corner/libprov/tree/d5d381f71c90fe0c91f861784b715b189554f1f2).
  После частичной линковки и локализации символов в `DT_NEEDED`
  осталась только `libc.so.6`. Встроенный провайдер загружен с
  недоступным каталогом модулей. В примере использован одноимённый
  внешний символ `SSL_CTX_new` для проверки изоляции.
- [x] На исходном OpenSSL проверка X.509 завершалась ошибкой
  `unknown message digest algorithm`. С адаптированными патчами
  `openssl-asn1_item_verify_ctx-3.6.patch` и
  `openssl-x509_sig_info_init-3.6.patch` проверены подписи самоподписанных
  сертификатов ГОСТ-2012 на 256 и 512 бит, загрузка сертификатов
  и соответствующих ключей в `SSL_CTX`.
- [x] По решению пользователя для Envoy выбран OpenSSL 3.5.10.
  Предыдущая проверка на 3.6.5 с двумя патчами завершилась ошибкой
  `no cipher match` при выборе наборов ГОСТ для TLS 1.2. Общий профиль
  OpenSSL NELL оставлен без изменений.
- [x] К чистому тегу `openssl-3.5.10` последовательно применены все
  [шесть патчей для 3.5](https://github.com/gost-engine/engine/blob/3fb9735ddb8177c473bfba330db291400a6a851d/.github/before_script.sh#L21-L29)
  без правок. GCC 14 собрал статические архивы OpenSSL, провайдера и
  [bssl-compat](../../nell/www/envoy/README.md). В исполняемом файле
  локальной проверки `DT_NEEDED` содержит только libc и загрузчик.
  Каталог модулей OpenSSL был недоступен.
- [x] На уровне API bssl-compat проверены различные самоподписанные
  сертификаты клиента и сервера. Ключи ГОСТ-2012 на 256 и 512 бит
  распознаны через `EVP_PKEY_is_a` с идентификаторами 979 и 980.
  Результаты локальных обменов приведены в таблице ниже.
- [x] Для gRPC 1.72.0 с Abseil 20250814.1 собраны
  `ssl_transport_security.cc` и `ssl_transport_security_utils.cc`.
  При частичной линковке (`ld -r`) двух объектных файлов с
  `libbssl-compat.a` разрешились все 130 проверенных ссылок на TLS API.
  Эта проверка охватывала только указанные ссылки. Из `bazel/grpc.patch`
  применена часть для `promise_factory.h` с пересчётом строк. Полный патч
  принят Bazel при извлечении графа на этапе 3.
- [x] Собраны статические `libgrpc.a` и `libgrpc++.a`. Проверен вызов RPC
  через HTTP/2 с взаимной проверкой сертификатов ГОСТ. Результаты ниже.
- Реестр NELL предназначен для локальной разработки. Проверка с его
  образами не блокирует переход к этапу 2. Проверки через Envoy, SDS
  и каналы управления Istio остаются до сборки прокси.

### Этап 2 — исходный состав и зависимости

В сохранённой сводке `aquery` для `//:envoy` учтено 36 911 действий.
Доступны команда линковки и выборка действий генерации. В таблицах
49 позиций из этих данных и правил внешней сборки, ещё 9 возможных
входов из правил Envoy выделены отдельно. Полный список входов компиляции
и транзитивных зависимостей инструментов устанавливается по действиям
этапа 3. Наличие архива в исходной линковке не подтверждает его
совместимость с OpenSSL.

**Расширения.** [Конфигурация Istio](https://github.com/istio/proxy/blob/1.28.6/bazel/extension_config/extensions_build_config.bzl)
содержит 218 записей после отбора, включая девять contrib. Сам Istio
отключает `envoy.transport_sockets.tcp_stats`. Сохраняются все пять
[целей Istio](https://github.com/istio/proxy/blob/1.28.6/BUILD) для
workload discovery, ALPN, статистики, метаданных HTTP и обмена метаданными
сетевого фильтра. Проверить присутствие восьми согласованных компонентов
в целевом графе после переноса настроек OpenSSL. Для QAT и CryptoMB
отдельно проверить обращения к API закрытых ключей.

**Источники.** Версии, ссылки и лицензии взяты из описаний
[Envoy](https://github.com/envoyproxy/envoy/blob/v1.36.6/bazel/repository_locations.bzl)
и [API](https://github.com/envoyproxy/envoy/blob/v1.36.6/api/bazel/repository_locations.bzl),
дополнены по исходникам. Для проектов с несколькими лицензиями указана
как минимум одна доступная лицензия. Для DLB указан SPDX файла
`dlb/libdlb/dlb.c`. Envoy и его API поставляются вместе под Apache-2.0,
Istio Proxy также использует Apache-2.0. Для целевого TLS нужны
[OpenSSL](https://github.com/openssl/openssl/tree/openssl-3.5.10),
[провайдер](https://github.com/gost-engine/engine/tree/3fb9735ddb8177c473bfba330db291400a6a851d)
и [envoy-openssl](https://github.com/envoyproxy/envoy-openssl/tree/57a90284750b517d00643435da9a29b3725d9065)
с лицензией Apache-2.0. Порядок шести патчей OpenSSL, патча провайдера
и патча обёрток указан в [инструкции](../../nell/www/envoy/README.md).
Общий профиль `security/openssl` 3.6.5 эту подготовку не выполняет.

**Чтение таблиц.** Прочерк означает отсутствие отдельного профиля
в Makefile или явной правки в соответствующем правиле. Файлы отсчитываются
от [bazel/](https://github.com/envoyproxy/envoy/tree/v1.36.6/bazel),
префикс `api/` означает [api/bazel/](https://github.com/envoyproxy/envoy/tree/v1.36.6/api/bazel).
Сначала задаётся BUILD, затем применяются патчи с `-p1`, затем команды
`patch_cmds`. Имена констант раскрываются в правилах репозиториев.
Указаны правила исходного Envoy. В частности, для gRPC исходное
перенаправление `@openssl → @boringssl` при переходе на OpenSSL нужно
заменить привязкой к bssl-compat. При проверке GNU patch первые пять
файлов `grpc.patch` проходят dry-run отдельно. На строке 128 целого
патча GNU patch сообщает об ошибке формата. Для последнего файла
`promise_factory.h` проверено применение через `git apply --recount`.

**Сопоставление с NELL.** У zlib и xxHash совпадают версии. Патч
zlib меняет CMake, профиль использует `./configure`. xxHash получает
описание BUILD без изменений исходников. Профиль nghttp2 использует
Autotools, исправление CMake для Windows в него не перенесено.
У zstd нет патча в правиле Envoy. Подмена версий nghttp2 и zstd
версиями NELL пока не проверена.

**Инструменты и генерация.** Для анализа используется Bazel 7.7.1.
В NELL доступны Make 4.4.1, CMake 4.5.1, Ninja 1.13.2, patch 2.8.1,
binutils 2.47. В исходной сборке участвуют GCC 14, Go 1.24.6
из [dependency_imports.bzl](https://github.com/envoyproxy/envoy/blob/v1.36.6/bazel/dependency_imports.bzl),
Python и JDK. Protobuf даёт protoc 29.3 и генераторы upb, gRPC —
grpc_cpp_plugin. PGV, protoc-gen-go и go-protoc-bin собираются для хоста.
[ANTLR 4.13.1](https://github.com/google/cel-cpp/blob/v0.13.0/bazel/deps.bzl)
использует JAR для генерации парсера CEL и C++ runtime в прокси.
Для V8 нужны Torque, генерация данных инспектора и списка встроенных
операций. Envoy формирует номера версий и HTML административного интерфейса.
Проекты, поставляющие и генератор, и библиотеку, перечислены один раз.

### Инструменты

| Репозиторий и источник | Версия или ревизия | Лицензия | Профиль NELL | Подготовка по порядку |
| --- | --- | --- | --- | --- |
| [`io_bazel_rules_go`](https://github.com/bazelbuild/rules_go/releases/download/v0.53.0/rules_go-v0.53.0.zip) | `0.53.0` | Apache-2.0 | — | — |

### Генераторы

| Репозиторий и источник | Версия или ревизия | Лицензия | Профиль NELL | Подготовка по порядку |
| --- | --- | --- | --- | --- |
| [`antlr4_runtimes`](https://github.com/antlr/antlr4/archive/refs/tags/4.13.1.zip) | `4.13.1` | BSD-3-Clause | — | — |
| [`com_envoyproxy_protoc_gen_validate`](https://github.com/bufbuild/protoc-gen-validate/archive/refs/tags/v1.0.4.zip) | `1.0.4` | Apache-2.0 | — | `api/pgv.patch` |
| [`com_github_grpc_grpc`](https://github.com/grpc/grpc/archive/v1.72.0.tar.gz) | `1.72.0` | Apache-2.0 | — | `grpc.patch` |
| [`com_google_cel_cpp`](https://github.com/google/cel-cpp/archive/v0.13.0.tar.gz) | `0.13.0` | Apache-2.0 | — | `foreign_cc/cel-cpp.patch` |
| [`com_google_protobuf`](https://github.com/protocolbuffers/protobuf/releases/download/v29.3/protobuf-29.3.tar.gz) | `29.3` | Protocol Buffers | — | `protobuf.patch` |
| [`org_golang_google_protobuf`](https://github.com/protocolbuffers/protobuf-go/tree/v1.28.1) | `1.28.1` | BSD-3-Clause | — | — |
| [`v8`](https://github.com/v8/v8/archive/refs/tags/13.8.258.26.tar.gz) | `13.8.258.26` | BSD-3-Clause + third_party | — | `v8.patch` → `v8_ppc64le.patch` → `find ./src ./include -type f -exec sed -i.bak -e 's!#include "third_party/simdutf/simdutf.h"!#include "simdutf.h"!' {} \;` → `find ./src ./include -type f -exec sed -i.bak -e 's!#include "third_party/fp16/src/include/fp16.h"!#include "fp16.h"!' {} \;` → `find ./src ./include -type f -exec sed -i.bak -e 's!#include "third_party/dragonbox/src/include/dragonbox/dragonbox.h"!#include "dragonbox/dragonbox.h"!' {} \;` → `find ./src ./include -type f -exec sed -i.bak -e 's!#include "third_party/fast_float/src/include/fast_float/!#include "fast_float/!' {} \;` |

### Библиотеки

| Репозиторий и источник | Версия или ревизия | Лицензия | Профиль NELL | Подготовка по порядку |
| --- | --- | --- | --- | --- |
| [`boringssl`](https://github.com/google/boringssl/archive/0.20250514.0.tar.gz) | `0.20250514.0` | Mixed | замена через bssl-compat | — |
| [`com_github_alibaba_hessian2_codec`](https://github.com/alibaba/hessian2-codec/archive/6f5a64770f0374a761eece13c8863b80dc5adcd8.tar.gz) | `6f5a64770f0374a761eece13c8863b80dc5adcd8` | Apache-2.0 | — | — |
| [`com_github_axboe_liburing`](https://github.com/axboe/liburing/archive/liburing-2.12.tar.gz) | `2.12` | MIT / LGPL-2.1 (src) | — | `BUILD_ALL_CONTENT` |
| [`com_github_c_ares_c_ares`](https://github.com/c-ares/c-ares/releases/download/v1.34.6/c-ares-1.34.6.tar.gz) | `1.34.6` | c-ares | — | `BUILD_ALL_CONTENT` → `c-ares.patch` |
| [`com_github_cncf_xds`](https://github.com/cncf/xds/archive/2ac532fd44436293585084f8d94c6bdb17835af0.tar.gz) | `2ac532fd44436293585084f8d94c6bdb17835af0` | Apache-2.0 | — | — |
| [`com_github_cyan4973_xxhash`](https://github.com/Cyan4973/xxHash/archive/v0.8.3.tar.gz) | `0.8.3` | BSD-2-Clause | lib/libxxhash 0.8.3 | `external/xxhash.BUILD` |
| [`com_github_datadog_dd_trace_cpp`](https://github.com/DataDog/dd-trace-cpp/archive/v0.2.2.tar.gz) | `0.2.2` | Apache-2.0 | — | — |
| [`com_github_envoyproxy_sqlparser`](https://github.com/envoyproxy/sql-parser/archive/3b40ba2d106587bdf053a292f7e3bb17e818a57f.tar.gz) | `3b40ba2d106587bdf053a292f7e3bb17e818a57f` | MIT | — | `external/sqlparser.BUILD` |
| [`com_github_facebook_zstd`](https://github.com/facebook/zstd/archive/v1.5.7.tar.gz) | `1.5.7` | BSD-3-Clause / GPL-2.0 | utils/zstd 1.6.0 | `BUILD_ALL_CONTENT` |
| [`com_github_google_flatbuffers`](https://github.com/google/flatbuffers/archive/v25.9.23.tar.gz) | `25.9.23` | Apache-2.0 | — | — |
| [`com_github_google_jwt_verify`](https://github.com/google/jwt_verify_lib/archive/b59e8075d4a4f975ba6f109e1916d6e60aeb5613.tar.gz) | `b59e8075d4a4f975ba6f109e1916d6e60aeb5613` | Apache-2.0 | — | — |
| [`com_github_google_quiche`](https://github.com/google/quiche/archive/9d155f645b33e283ca741ba16002a71ed382cbf0.tar.gz) | `9d155f645b33e283ca741ba16002a71ed382cbf0` | BSD-3-Clause | — | `external/quiche.BUILD` → `find quiche/ -type f -name "*.bazel" -delete` |
| [`com_github_google_tcmalloc`](https://github.com/google/tcmalloc/archive/5da4a882003102fba0c0c0e8f6372567057332eb.tar.gz) | `5da4a882003102fba0c0c0e8f6372567057332eb` | Apache-2.0 | — | `tcmalloc.patch` |
| [`com_github_intel_ipp_crypto_crypto_mb`](https://github.com/intel/cryptography-primitives/archive/refs/tags/v1.2.0.tar.gz) | `1.2.0` | Apache-2.0 | — | `BUILD_ALL_CONTENT` |
| [`com_github_intel_qatlib`](https://github.com/intel/qatlib/archive/refs/tags/24.02.0.tar.gz) | `24.02.0` | BSD-3-Clause | — | `BUILD_ALL_CONTENT` |
| [`com_github_jbeder_yaml_cpp`](https://github.com/jbeder/yaml-cpp/archive/0.8.0.tar.gz) | `0.8.0` | MIT | — | — |
| [`com_github_libevent_libevent`](https://github.com/libevent/libevent/archive/62c152d9a7cd264b993dad730c4163c6ede2e0a3.tar.gz) | `62c152d9a7cd264b993dad730c4163c6ede2e0a3` | BSD-3-Clause | — | `BUILD_ALL_CONTENT` |
| [`com_github_luajit_luajit`](https://github.com/LuaJIT/LuaJIT/archive/871db2c84ecefd70a850e03a6c340214a81739f0.tar.gz) | `871db2c84ecefd70a850e03a6c340214a81739f0` | MIT | — | `BUILD_ALL_CONTENT` → `foreign_cc/luajit.patch` → `chmod u+x build.py` |
| [`com_github_nghttp2_nghttp2`](https://github.com/nghttp2/nghttp2/releases/download/v1.66.0/nghttp2-1.66.0.tar.gz) | `1.66.0` | MIT | lib/nghttp2 1.71.0 | `BUILD_ALL_CONTENT` → `foreign_cc/nghttp2.patch` |
| [`com_github_openhistogram_libcircllhist`](https://github.com/openhistogram/libcircllhist/archive/39f9db724a81ba78f5d037f1cae79c5a07107c8e.tar.gz) | `39f9db724a81ba78f5d037f1cae79c5a07107c8e` | Apache-2.0 | — | `external/libcircllhist.BUILD` |
| [`com_github_openzipkin_zipkinapi`](https://github.com/openzipkin/zipkin-api/archive/1.0.0.tar.gz) | `1.0.0` | Apache-2.0 | — | `ZIPKINAPI_BUILD_CONTENT` |
| [`com_github_skyapm_cpp2sky`](https://github.com/SkyAPM/cpp2sky/archive/v0.6.0.tar.gz) | `0.6.0` | Apache-2.0 | — | `com_github_skyapm_cpp2sky.patch` |
| [`com_google_absl`](https://github.com/abseil/abseil-cpp/archive/20250814.1.tar.gz) | `20250814.1` | Apache-2.0 | — | `abseil.patch` |
| [`com_google_cel_spec`](https://github.com/google/cel-spec/archive/v0.24.0.tar.gz) | `0.24.0` | Apache-2.0 | — | — |
| [`com_google_googleapis`](https://github.com/googleapis/googleapis/archive/fd52b5754b2b268bc3a22a10f29844f206abb327.tar.gz) | `fd52b5754b2b268bc3a22a10f29844f206abb327` | Apache-2.0 | — | — |
| [`com_google_protoconverter`](https://github.com/grpc-ecosystem/proto-converter/archive/1db76535b86b80aa97489a1edcc7009e18b67ab7.zip) | `1db76535b86b80aa97489a1edcc7009e18b67ab7` | Apache-2.0 | — | `com_google_protoconverter.patch` → `rm src/google/protobuf/stubs/common.cc` → `rm src/google/protobuf/stubs/common.h` → `rm src/google/protobuf/stubs/common_unittest.cc` → `rm src/google/protobuf/util/converter/port_def.inc` → `rm src/google/protobuf/util/converter/port_undef.inc` |
| [`com_google_protofieldextraction`](https://github.com/grpc-ecosystem/proto-field-extraction/archive/d5d39f0373e9b6691c32c85929838b1006bcb3fb.zip) | `d5d39f0373e9b6691c32c85929838b1006bcb3fb` | Apache-2.0 | — | — |
| [`com_googlesource_code_re2`](https://github.com/google/re2/archive/2023-11-01.tar.gz) | `2023-11-01` | BSD-3-Clause | — | — |
| [`dev_cel`](https://github.com/google/cel-spec/archive/v0.24.0.tar.gz) | `0.24.0` | Apache-2.0 | — | — |
| [`googleurl`](https://github.com/google/gurl/archive/dd4080fec0b443296c0ed0036e1e776df8813aa7.tar.gz) | `dd4080fec0b443296c0ed0036e1e776df8813aa7` | BSD-3-Clause | — | `external/googleurl.patch` |
| [`grpc_httpjson_transcoding`](https://github.com/grpc-ecosystem/grpc-httpjson-transcoding/archive/a6e226f9a2e656a973df3ad48f0ee5efacce1a28.tar.gz) | `a6e226f9a2e656a973df3ad48f0ee5efacce1a28` | Apache-2.0 | — | — |
| [`highway`](https://github.com/google/highway/archive/refs/tags/1.2.0.tar.gz) | `1.2.0` | Apache-2.0 | — | `highway-ppc64le.patch` |
| [`http_parser`](https://github.com/envoyproxy/envoy/tree/v1.36.6/bazel/external/http_parser) | `2.9.4` | MIT | в дереве Envoy | — |
| [`intel_dlb`](https://downloadmirror.intel.com/819078/dlb_linux_src_release_8.8.0.txz) | `8.8.0` | BSD-3-Clause (libdlb) | — | `filegroup libdlb` → `foreign_cc/dlb.patch` → `cp dlb/driver/dlb2/uapi/linux/dlb2_user.h dlb/libdlb/` |
| [`net_zlib`](https://github.com/madler/zlib/archive/v1.3.1.tar.gz) | `1.3.1` | zlib | lib/zlib 1.3.1 | `BUILD_ALL_CONTENT` → `foreign_cc/zlib.patch` |
| [`opentelemetry_proto`](https://github.com/open-telemetry/opentelemetry-proto/archive/v1.8.0.tar.gz) | `1.8.0` | Apache-2.0 | — | `OPENTELEMETRY_BUILD_CONTENT` |
| [`org_brotli`](https://github.com/google/brotli/archive/v1.1.0.tar.gz) | `1.1.0` | MIT | — | — |
| [`prometheus_metrics_model`](https://github.com/prometheus/client_model/archive/v0.6.2.tar.gz) | `0.6.2` | Apache-2.0 | — | `PROMETHEUSMETRICS_BUILD_CONTENT` |
| [`proxy_wasm_cpp_host`](https://github.com/proxy-wasm/proxy-wasm-cpp-host/archive/65bb78fbf8beb6d3670701d35711e691c0c4c4ce.tar.gz) | `65bb78fbf8beb6d3670701d35711e691c0c4c4ce` | Apache-2.0 | — | `proxy_wasm_cpp_host.patch` |
| [`simdutf`](https://github.com/simdutf/simdutf/releases/download/v7.3.4/singleheader.zip) | `7.3.4` | MIT | — | `external/simdutf.BUILD` |
| [`skywalking_data_collect_protocol`](https://github.com/apache/skywalking-data-collect-protocol/archive/v10.2.0.tar.gz) | `10.2.0` | Apache-2.0 | — | `skywalking_data_collect_protocol.patch` |

### Дополнительные входы

| Репозиторий и источник | Версия или ревизия | Лицензия | Профиль NELL | Подготовка по порядку |
| --- | --- | --- | --- | --- |
| [`com_github_fmtlib_fmt`](https://github.com/fmtlib/fmt/releases/download/12.0.0/fmt-12.0.0.zip) | `12.0.0` | fmt | — | `external/fmtlib.BUILD` |
| [`com_github_gabime_spdlog`](https://github.com/gabime/spdlog/archive/v1.15.3.tar.gz) | `1.15.3` | MIT | — | `external/spdlog.BUILD` |
| [`com_github_mirror_tclap`](https://github.com/mirror/tclap/archive/v1.2.5.tar.gz) | `1.2.5` | MIT | — | `external/tclap.BUILD` |
| [`com_github_nlohmann_json`](https://github.com/nlohmann/json/archive/v3.12.0.tar.gz) | `3.12.0` | MIT | — | — |
| [`dragonbox`](https://github.com/jk-jeon/dragonbox/archive/6c7c925b571d54486b9ffae8d9d18a822801cbda.zip) | `6c7c925b571d54486b9ffae8d9d18a822801cbda` | Apache-2.0 с LLVM exception / Boost | — | `external/dragonbox.BUILD` |
| [`fast_float`](https://github.com/fastfloat/fast_float/archive/refs/tags/v7.0.0.tar.gz) | `7.0.0` | MIT | — | — |
| [`fp16`](https://github.com/Maratyszcza/FP16/archive/0a92994d729ff76a58f692d3028ca1b64b145d91.zip) | `0a92994d729ff76a58f692d3028ca1b64b145d91` | MIT | — | `external/fp16.BUILD` |
| [`org_boost`](https://archives.boost.io/release/1.84.0/source/boost_1_84_0.tar.gz) | `1.84.0` | Boost | — | `filegroup header` |
| [`proxy_wasm_cpp_sdk`](https://github.com/proxy-wasm/proxy-wasm-cpp-sdk/archive/dc4f37efacd2ff7bf2e8f36632f22e1e99347f3e.tar.gz) | `dc4f37efacd2ff7bf2e8f36632f22e1e99347f3e` | Apache-2.0 | — | `proxy_wasm_cpp_sdk.patch` |

### Этап 3 — извлечение графа, 2026-12-24

Добавлены [отдельный образ](../../nell/www/envoy/manifest.Dockerfile),
[экстрактор](../../nell/www/envoy/build/extract.py) и
[инструкция](../../nell/www/envoy/README.md). При анализе `//:envoy`
использованы Istio Proxy `83e1e71eef864c54324fc507b0364bd5879f2d24`,
Envoy v1.36.6, GCC 14, Bazel 7.7.1 и конфигурация release.
В корневом WORKSPACE зарегистрирован статический вариант bssl-compat.
Из выбранной ревизии интеграции перенесено также правило `version_lib`,
чтобы параметр выбора целей `boringssl=fips` не подменял строку версии TLS.

Bazel проанализировал 1 109 пакетов. От корневой линковки прослежены
11 129 целевых действий и 2 720 действий для хоста, 71 027 файлов
и 13 421 группа входов. Сохранено 2 695 списков аргументов файлов
параметров. Проверены индексы входов, выходов и производителей.
Для `stable-status.txt` и `volatile-status.txt` Bazel не выдаёт действие
в aquery. Эти два входа помечены отдельно с указанием команды Istio.
Граф описывает планируемые действия. Сборка Envoy не запускалась.
Сравнение с исходным графом и включение манифеста в Git относятся к этапу 4.

### Этап 4 — согласованный состав

По итогам сравнения с исходной линковкой согласованы замена BoringSSL
на bssl-compat и отключение QUIC и HTTP/3 с тремя регистрациями и их
зависимостями из [ADR](../../nell/www/envoy/ADR.md). Других потерь
расширений при сравнении не выявлено. Включение манифеста в Git отложено
по указанию пользователя.

### Этап 5 — генерация Ninja

[Генератор](../../nell/www/envoy/build/generate.py) принимает путь к JSON
и пишет `build.ninja` и каталог `.ninja-data` в текущий каталог.
Они используются вместе в подготовленном дереве Istio Proxy.
Группы входов представлены целями phony. Команды инструментов и целевой
сборки используют раздельные пути исходного графа. Для линковки и создания
архивов генератор восстанавливает файлы параметров из списков аргументов.
Отдельно создаётся заголовок `version_number.h`, который включён из
`version.h`, но отсутствует в чистом графе aquery.

На данных сохранённого вывода aquery после обработки экстрактором
с заданными отдельно ревизиями Ninja разобрал 13 842 команды.
Проверены создание файлов статуса, заголовка версии и файла параметров
Envoy. Все 5 534 аргумента совпали с исходной командой после имени
компилятора, включая 1 302 пары границ whole-archive. Неизвестное действие
остановило генерацию с указанием цели `//:envoy`.

Остаётся проверить полноту обнаруживаемых при компиляции заголовков,
подготовку внешних деревьев и инструментов, выполнение генераторов кода,
сборку внешних библиотек и линковку. Граф пока использует команды
выбранной конфигурации Bazel, включая её флаги компиляции и линковки.
Соответствие результата контракту NELL не проверено.

## Verification

### Локальные проверки bssl-compat, 2026-12-24

Клиент и сервер использовали разные самоподписанные сертификаты ГОСТ-2012.
При успешном обмене каждая сторона проверяла сертификат другой стороны.
В столбцах указан размер ключа в битах. PEM загружался из памяти,
PKCS#12 создавался с параметрами защиты контейнера по умолчанию.

| Сценарий | PEM 256 | PEM 512 | PKCS#12 256 | PKCS#12 512 |
| --- | --- | --- | --- | --- |
| mTLS 1.2, `GOST2012-MAGMA-MAGMAOMAC` | Успех | Успех | Успех | Успех |
| mTLS 1.3, выбор по умолчанию, `TLS_AES_256_GCM_SHA384` | Успех | Успех | Успех | Успех |
| mTLS 1.3, явный выбор через таблицу OpenSSL, `TLS_GOSTR341112_256_WITH_MAGMA_MGM_L` | Успех | Успех | Успех | Успех |
| TLS 1.2, клиент не доверяет сертификату сервера | Отклонён | Отклонён | Не проверено | Не проверено |
| TLS 1.3, клиент не доверяет сертификату сервера | Отклонён | Отклонён | Не проверено | Не проверено |

Успешны 12 из 12 обменов mTLS. Во всех четырёх отрицательных сценариях
клиент прервал соединение с ошибкой `certificate verify failed`.
Обмен выполнялся локально через пару BIO без запуска gRPC, Envoy и Istio.

### Локальная проверка gRPC, 2026-12-24

На Linux x86_64 с GCC 14 собраны gRPC 1.72.0 и тестовый исполняемый файл
с клиентом и сервером. Использованы CMake и Ninja без генерации кода.
Для Protobuf 29.3 и Abseil 20250814.1 применена часть
[`bazel/protobuf.patch`](https://github.com/envoyproxy/envoy-openssl/blob/57a90284750b517d00643435da9a29b3725d9065/bazel/protobuf.patch)
для `arena.h`. Она устраняет зависимость от удалённого заголовка
`absl/utility/internal/if_constexpr.h`. В локальном проекте CMake
устаревшая ссылка Protobuf на `absl::if_constexpr` разрешена пустой
интерфейсной целью.

Архивы собраны из исходников. Для OpenSSL 3.5.10 с шестью патчами
использованы параметры профиля NELL `shared enable-zlib enable-zstd`.
К `libbssl-compat.a` при линковке добавлены статические zlib 1.3.1
и zstd 1.6.0. В `DT_NEEDED` остались `libc.so.6`, `libm.so.6` и
`ld-linux-x86-64.so.2`. Каталог модулей OpenSSL был недоступен.

Клиент и сервер работали в одном процессе через TCP на `127.0.0.1`.
Каждая сторона использовала собственный сертификат PEM и доверяла
сертификату второй стороны. Проверялись имена обеих сторон в контексте
аутентификации gRPC, статус RPC и точное совпадение ответа с запросом.
Для TLS 1.2 задано `GRPC_SSL_CIPHER_SUITES=GOST2012-MAGMA-MAGMAOMAC`.
В TLS 1.3 ГОСТ использовался для сертификатов, данные шифровались AES.

| Сценарий | ГОСТ-2012, 256 бит | ГОСТ-2012, 512 бит |
| --- | --- | --- |
| Echo, TLS 1.2, `GOST2012-MAGMA-MAGMAOMAC` | OK | OK |
| Echo, TLS 1.3, `TLS_AES_256_GCM_SHA384` | OK | OK |
| Клиент не доверяет серверу, TLS 1.2 и 1.3 | Оба вызова отклонены | Оба вызова отклонены |
| Сервер не доверяет клиенту, TLS 1.2 и 1.3 | Оба вызова отклонены | Оба вызова отклонены |

Во всех восьми отрицательных сценариях обработчик RPC не получил запрос.
Клиент получил `UNAVAILABLE`. В журнале отказа вместе с причиной
`self-signed certificate` выводилось `UNSUPPORTED_PROTOCOL`, хотя при
восстановлении доверия та же версия TLS работала.

### Проверки по этапам

| Check / reference | Expected outcome | Observed outcome / evidence |
| --- | --- | --- |
| TLS-транспорт gRPC, компиляция и частичная линковка | Объектные файлы используют TLS API из `libbssl-compat.a` | Собраны 2 из 2 выбранных файлов. Разрешены 130 из 130 проверенных ссылок |
| gRPC, проверка во время работы | Клиент и сервер устанавливают mTLS с сертификатами ГОСТ и выполняют RPC | Успешны 4 из 4 вызовов Echo. Отклонены 8 из 8 вызовов с недоверенным сертификатом |
| Повторное извлечение при одинаковых входах | Одинаковый манифест без путей конкретного хоста | Два запуска aquery и экспорта дали побайтно одинаковые файлы по 55 033 926 байт. Путей рабочего каталога и кеша Bazel нет |
| Сопоставление графов и ADR | Каждое исключение объяснено, обязательные действия и расширения сохранены | В замыкании линковки подтверждены ALPN, Istio Stats, Peer Metadata, Metadata Exchange и Workload Discovery. Исключения согласованы. Полнота входов компиляции не подтверждена |
| Ручное обновление по README | Новый манифест можно получить и проверить отдельно от обычной сборки | Анализ и экспорт проверены вне Docker. Docker отсутствует. При получении envoy-openssl через Git оборвался поток HTTP/2. Для проверки использованы распакованные исходники закреплённых ревизий |
| [Проверки NELL](../../nell/README.md#проверка-сборки) | `make envoy` без Bazel и его кеша, корректная линковка и состав пакета, совпадающие SHA-256 двух сборок | Не выполнено |
| Целевой граф и команда линковки | Подтверждено использование `bssl-compat` и OpenSSL из NELL для TLS в Envoy. Проверены транзитивные зависимости на повторное подключение BoringSSL | В команде линковки есть libbssl-compat.a, в замыкании нет внешних репозиториев boringssl, boringssl_fips и aws_lc. Для version_lib задан OpenSSL. Линковка с артефактами NELL не проверена |
| OpenSSL и ГОСТ в Envoy | Проверить состав линковки и установить TLS-соединение через собранный Envoy с сертификатами ГОСТ во всех предусмотренных сценариях. Зафиксировать фактически согласованные параметры и проверить сохранение штатного mTLS Istio | Локальный mTLS через bssl-compat проверен. Envoy и Istio не проверены |
| Загрузка библиотек и провайдера | При выполнении операций ГОСТ не требуется загрузка внешних libssl, libcrypto и модуля ГОСТ. Учтена загрузка через `dlopen()`, невидимая в `DT_NEEDED` | Проверено на отдельном архиве. Для Envoy не выполнено |
| Идентификация сборки | Сведения о версиях и ревизиях Envoy и Istio Proxy соответствуют использованным исходникам | Не выполнено |
| Состав Debian-пакета | `Static-Built-Using` охватывает фактически встроенные зависимости, включая транзитивные | Не выполнено |

## Decisions and related ADRs

[Проектный ADR](../../nell/www/envoy/ADR.md) описывает статическую интеграцию OpenSSL,
исключения QUIC и HTTP/3 и требования к порядку линковки.

## Deferred work

Отдельные профили для недостающих зависимостей согласовать после
инвентаризации. Изменения общих правил NELL в план не входят.

## Completion record

Целевой граф извлечён. Начат перенос графа в Ninja. Сборка Envoy и проверка TLS через Envoy не выполнены.
