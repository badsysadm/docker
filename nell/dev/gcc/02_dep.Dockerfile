ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc
ARG VERSION=16.2.0
ARG GLIBC_VERSION=2.44
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/system/glibc:${GLIBC_VERSION} AS glibc_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=glibc_image /target/usr/include/ /src/sysroot/usr/include/
COPY --from=glibc_image /target/usr/lib64/ /src/sysroot/usr/lib64/
COPY --from=glibc_image /target/lib64/ /src/sysroot/lib64/
RUN cp -R /usr/include/linux /usr/include/asm-generic /usr/lib/linux/uapi/x86/asm /src/sysroot/usr/include/ && \
    ln -s lib64 /src/sysroot/usr/lib && \
    ln -s lib64 /src/sysroot/lib

COPY --from=zlib_image /target/usr/include/ /usr/local/include/
COPY --from=zlib_image /target/usr/lib/*/libz.a /usr/local/lib/
COPY --from=zstd_image /target/usr/include/ /usr/local/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /usr/local/lib/libzstd.a
RUN cp "$(gcc -print-file-name=libgmp.a)" \
       "$(gcc -print-file-name=libmpfr.a)" \
       "$(gcc -print-file-name=libmpc.a)" \
       "$(gcc -print-file-name=libisl.a)" /usr/local/lib/

COPY --from=src_image /src/ /src/
