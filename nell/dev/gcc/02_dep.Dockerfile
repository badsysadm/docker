ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc
ARG VERSION=16.2.0
ARG ZLIB_VERSION=1.3.1
ARG ZSTD_VERSION=1.6.0

FROM ${REGISTRY}/src/dev/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/lib/zlib:${ZLIB_VERSION} AS zlib_image
FROM ${REGISTRY}/bin/utils/zstd:${ZSTD_VERSION} AS zstd_image
FROM ${REGISTRY}/get/source:latest AS xml_src
ARG LIBXML2_VERSION=2.15.4

RUN mkdir -p /src/libxml2 && \
    wget --tries=3 -nv -O- "https://download.gnome.org/sources/libxml2/${LIBXML2_VERSION%.*}/libxml2-${LIBXML2_VERSION}.tar.xz" 2>/tmp/libxml2-wget.err | \
    tar -xJf - -C /src/libxml2 --strip-components=1 || { cat /tmp/libxml2-wget.err >&2; exit 1; }

FROM ${REGISTRY}/get/dep:latest AS dep_base
COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

FROM dep_base AS xml_build
COPY --from=xml_src /src/libxml2/ /src/libxml2/
WORKDIR /src/libxml2
RUN CFLAGS="-O2 -fPIC -ffunction-sections -fdata-sections" ./configure \
        --prefix=/opt/libxml2 \
        --enable-static \
        --disable-shared \
        --without-python \
        --without-zlib \
        --without-icu \
        --without-readline && \
    make -j$(nproc) libxml2.la && \
    make install-libLTLIBRARIES && \
    make -C include install

FROM dep_base AS build
COPY --from=xml_build /opt/libxml2/include/ /opt/libxml2/include/
COPY --from=xml_build /opt/libxml2/lib/libxml2.a /opt/libxml2/lib/libxml2.a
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
