ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-gcc-15.2.0
ARG VERSION=15.2.0
ARG BINUTILS_VERSION=2.30
ARG MUSL_VERSION=1.2.5

FROM ${REGISTRY}/bin/bootstrap/10-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/15-bs-musl-${MUSL_VERSION}-gcc:${MUSL_VERSION} AS libc
FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
ENV CFLAGS="-O2 -g0" CXXFLAGS="-O2 -g0"
ENV CFLAGS_FOR_TARGET="-O2 -g0" CXXFLAGS_FOR_TARGET="-O2 -g0"
ENV CC=gcc CXX=g++ LDFLAGS=-static MAKEINFO=true
ENV GMP_LIBS="-lmpc -lmpfr -lgmp /usr/lib/tcc/libtcc1.a"
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN /tools/patch /src/patches/_build.patch
WORKDIR /src/build
RUN LIBS="${GMP_LIBS}" ../pkg/configure --prefix=/usr --libdir=/usr/lib --build=x86_64-linux-musl \
    --enable-threads=posix --disable-shared --disable-bootstrap \
    --with-specs='-static' \
    --enable-languages=c,c++ --disable-libstdcxx-pch --disable-multilib --disable-nls --disable-werror \
    --disable-libsanitizer --disable-libquadmath --disable-libgomp \
    --disable-libssp --disable-libatomic --disable-libitm --disable-lto --without-isl
RUN make -j8 HOST_GMPLIBS="${GMP_LIBS}" \
    MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
    all-host all-target
RUN make -j1 HOST_GMPLIBS="${GMP_LIBS}" \
    MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
    installdirs install-host install-target DESTDIR=/src/target
RUN ln -s gcc /src/target/usr/bin/cc
RUN rm -rf /src/target/usr/share/doc /src/target/usr/share/man /src/target/usr/share/info

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GCC and G++ on x86_64 musl"

COPY --from=binutils /target/ /target/
COPY --from=libc /target/ /target/
COPY --from=build /src/target/ /target/
