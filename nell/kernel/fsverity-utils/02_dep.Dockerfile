ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=fsverity-utils
ARG VERSION=1.7
ARG OPENSSL_VERSION=3.6.5
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/kernel/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/security/openssl:${OPENSSL_VERSION} AS openssl_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

# Use the existing nell library artifacts for static third-party linking.
COPY --from=openssl_image /target/usr/ /usr/
COPY --from=zlib_image /target/usr/ /usr/
COPY --from=zstd_image /target/usr/ /usr/

COPY --from=src_image /src/ /src/
