ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc
ARG VERSION=16.2.0

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS build
ARG SOURCE_DATE_EPOCH=0
ENV CARGO_NET_OFFLINE=true
ENV CARGO_INCREMENTAL=0

WORKDIR /src/build

RUN export LDFLAGS="-L/opt/gcc-deps/lib -static-libgcc -static-libstdc++ -Wl,--gc-sections -Wl,-z,relro,-z,now" && \
    CFLAGS_FOR_TARGET="-O2 -fPIC -ffunction-sections -fdata-sections" \
    CXXFLAGS_FOR_TARGET="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS_FOR_TARGET="-L/opt/gcc-deps/lib -Wl,--gc-sections -Wl,-z,relro,-z,now" \
    /src/gcc/configure \
        --prefix=/usr \
        --enable-languages=ada,algol68,c,c++,cobol,d,fortran,go,lto,m2,objc,obj-c++,rust \
        --enable-bootstrap \
        --enable-multiarch \
        --disable-multilib \
        --disable-nls \
        --enable-static \
        --enable-shared \
        --with-pic \
        --with-system-zlib \
        --with-target-system-zlib \
        --with-zstd=/opt/gcc-deps \
        --with-isl \
        --with-target-libxml2-include=/opt/libxml2/include/libxml2 \
        --with-target-libxml2-lib=/opt/libxml2/lib \
        --with-stage1-ldflags="${LDFLAGS}" \
        --with-boot-ldflags="${LDFLAGS}"

RUN make -j$(nproc) bootstrap-lean \
        BOOT_CFLAGS="-O2 -ffunction-sections -fdata-sections" \
        GNATLIBCFLAGS="-O2 -fPIC" \
        GDCFLAGS_FOR_TARGET="-O2 -fPIC" \
        GOCFLAGS_FOR_TARGET="-O2 -fPIC" \
        GM2FLAGS_FOR_TARGET="-O2 -fPIC" \
        A68FLAGS_FOR_TARGET="-O2 -fPIC" \
        SELFTEST_TARGETS=
RUN make install DESTDIR=/src/target SELFTEST_TARGETS=

RUN rm -rf \
    /src/target/usr/share/doc \
    /src/target/usr/share/man \
    /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Compiler Collection and language runtime libraries"

COPY --from=build /src/target/ /target/
