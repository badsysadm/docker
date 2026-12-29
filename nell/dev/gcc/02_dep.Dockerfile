ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc
ARG VERSION=16.2.0
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=zlib_image /target/usr/include/ /usr/local/include/
COPY --from=zlib_image /target/usr/lib/*/libz.a /usr/local/lib/
COPY --from=zstd_image /target/usr/include/ /usr/local/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/local/lib/libzstd.a
RUN cp "$(gcc -print-file-name=libgmp.a)" \
       "$(gcc -print-file-name=libmpfr.a)" \
       "$(gcc -print-file-name=libmpc.a)" \
       "$(gcc -print-file-name=libisl.a)" /usr/local/lib/

COPY --from=src_image /src/ /src/
