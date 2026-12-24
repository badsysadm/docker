# Статическая сборка TLS для Envoy

На первом этапе отдельно собирается `libbssl-compat.a` для Linux x86_64.
В архив входят обёртки Envoy, OpenSSL и встроенный провайдер ГОСТ.
Цель `make envoy` пока не зарегистрирована. См. [план](../../../doc/plans/envoy.md)
и [решение по линковке](ADR.md).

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
