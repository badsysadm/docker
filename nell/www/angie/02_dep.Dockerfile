ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=angie
ARG VERSION=1.12.6
ARG OPENSSL_VERSION=3.6.5

ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/www/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM ${REGISTRY}/get/dep:latest AS build

ARG OPENSSL_VERSION

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"'

COPY --from=openssl_image /target/usr/include/openssl/ /usr/local/include/openssl/
COPY --from=openssl_image /target/usr/lib64/libssl.a /usr/local/lib64/libssl.a
COPY --from=openssl_image /target/usr/lib64/libcrypto.a /usr/local/lib64/libcrypto.a

COPY --from=zstd_image /target/usr/include/ /usr/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/lib/x86_64-linux-gnu/libzstd.a
COPY --from=zstd_image /target/usr/lib/pkgconfig/libzstd.pc /usr/lib/pkgconfig/libzstd.pc

COPY --from=src_image /src/ /src/
