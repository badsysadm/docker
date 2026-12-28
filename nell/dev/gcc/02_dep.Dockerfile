ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc
ARG VERSION=16.2.0
ARG LIBXML2_VERSION=2.15.4
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/libxml2:${LIBXML2_VERSION} AS libxml2_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/get/dep:latest AS build

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

COPY --from=libxml2_image /target/usr/include/libxml2/ /opt/libxml2/include/libxml2/
COPY --from=libxml2_image /target/usr/lib/libxml2.a /opt/libxml2/lib/libxml2.a
COPY --from=zlib_image /target/usr/include/ /usr/include/
COPY --from=zlib_image /target/usr/lib/x86_64-linux-gnu/libz.a /opt/gcc-deps/lib/libz.a
COPY --from=zstd_image /target/usr/include/ /opt/gcc-deps/include/
COPY --from=zstd_image /target/usr/lib/libzstd.a /opt/gcc-deps/lib/libzstd.a
RUN cp /usr/lib/x86_64-linux-gnu/libgmp.a \
       /usr/lib/x86_64-linux-gnu/libmpfr.a \
       /usr/lib/x86_64-linux-gnu/libmpc.a \
       /usr/lib/x86_64-linux-gnu/libisl.a /opt/gcc-deps/lib/

COPY --from=src_image /src/ /src/
RUN sed -i 's/cargo build --offline /cargo build --offline --lib /' \
    /src/gcc/libgrust/libformat_parser/Makefile.in
RUN sed -i 's/libgcobol_la_LIBADD = -lxml2$/& -lz/' /src/gcc/libgcobol/Makefile.in
