ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc
ARG VERSION=16.2.0

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS build
ARG SOURCE_DATE_EPOCH=0

WORKDIR /src/build

RUN specs="%{!fstack-check*:%{!fstack-clash-protection:%{!fno-stack-clash-protection:-fstack-clash-protection}}} \
        %{!fcf-protection*:-fcf-protection=full} \
        %{!ftrivial-auto-var-init=*:-ftrivial-auto-var-init=zero} \
        %{!ffunction-sections:%{!fno-function-sections:-ffunction-sections}} \
        %{!fdata-sections:%{!fno-data-sections:-fdata-sections}} \
        %{!fplt:%{!fno-plt:-fno-plt}} \
        %{!r:%x{--gc-sections} %x{-zrelro} %x{-znow} %x{--as-needed} \
        %{!static:%{!static-pie:%x{-zpack-relative-relocs}}}}" && \
    CFLAGS="-O2 -ffunction-sections -fdata-sections" \
    CXXFLAGS="-O2 -ffunction-sections -fdata-sections" \
    LDFLAGS="-L/usr/local/lib -static-libgcc -static-libstdc++ -Wl,--gc-sections -Wl,-z,relro,-z,now" \
    CFLAGS_FOR_TARGET="-O2 -fPIC -ffunction-sections -fdata-sections" \
    CXXFLAGS_FOR_TARGET="-O2 -fPIC -ffunction-sections -fdata-sections" \
    LDFLAGS_FOR_TARGET="-L/usr/local/lib -Wl,--gc-sections -Wl,-z,relro,-z,now" \
    /src/gcc/configure \
        --prefix=/usr \
        --libdir=/usr/lib \
        --libexecdir=/usr/libexec \
        --with-slibdir=/usr/lib \
        --with-gxx-include-dir=/usr/include/c++ \
        --with-pkgversion=NELL \
        --with-arch=x86-64 \
        --with-tune=generic \
        --with-specs="${specs}" \
        --enable-default-pie \
        --enable-default-ssp \
        --enable-host-pie \
        --enable-host-bind-now \
        --enable-linker-build-id \
        --enable-threads=posix \
        --enable-gnu-indirect-function \
        --enable-gnu-unique-object \
        --enable-cet=auto \
        --disable-libstdcxx-debug \
        --enable-languages=c,c++,ada,go \
        --disable-bootstrap \
        --disable-multiarch \
        --disable-multilib \
        --disable-nls \
        --enable-static \
        --enable-shared \
        --with-pic \
        --with-system-zlib \
        --with-zstd=/usr/local \
        --with-isl

RUN host_arch="$(gcc -print-multiarch)" && \
    export C_INCLUDE_PATH="/usr/include/${host_arch}" \
           CPLUS_INCLUDE_PATH="/usr/include/${host_arch}" \
           LIBRARY_PATH="/usr/lib/${host_arch}" && \
    make -j$(nproc) \
        MULTILIB_OSDIRNAMES=m64=. \
        GNATLIBCFLAGS="-O2 -fPIC" \
        GOCFLAGS_FOR_TARGET="-O2 -fPIC" \
        SELFTEST_TARGETS= && \
    make install DESTDIR=/src/target SELFTEST_TARGETS=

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
