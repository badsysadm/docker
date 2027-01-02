ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=24-bs-gcc-glibc
ARG VERSION=15.2.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV MAKE=/tools/make M4=/tools/m4 MAKEINFO=true
ENV CFLAGS="-O1 -g0" CXXFLAGS="-O1 -g0"
ENV CFLAGS_FOR_TARGET="-O1 -g0 -fPIC" CXXFLAGS_FOR_TARGET="-O1 -g0 -fPIC"
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN /tools/patch /src/patches/_build.patch
COPY build/glibc.specs /src/bootstrap/glibc.specs
ENV CC="gcc -B/usr/bin/ -specs=/src/bootstrap/glibc.specs -mglibc"
ENV CXX="g++ -B/usr/bin/ -specs=/src/bootstrap/glibc.specs -mglibc"

WORKDIR /src/libstdc++
RUN CXXFLAGS="-O1 -g0 -fPIC" \
    ../pkg/libstdc++-v3/configure --build=x86_64-linux-gnu --host=x86_64-linux-gnu \
    --prefix=/src/host --libdir=/src/host/lib --with-gxx-include-dir=/src/host/include/c++ \
    --disable-multilib --disable-shared --disable-libstdcxx-pch --disable-nls \
    --disable-libstdcxx-filesystem-ts --disable-libstdcxx-backtrace
RUN make -j8
RUN make -j1 install

WORKDIR /src/build
ENV CXX="${CXX} -isystem /src/host/include/c++ -isystem /src/host/include/c++/x86_64-linux-gnu -L/src/host/lib"
RUN ../pkg/configure --prefix=/usr --libdir=/usr/lib --build=x86_64-linux-gnu \
    --disable-maintainer-mode --enable-threads=posix --disable-shared --disable-bootstrap \
    --enable-languages=c,c++ --disable-libstdcxx-pch --disable-multilib --disable-nls --disable-werror \
    --disable-libsanitizer --disable-libquadmath --disable-libgomp \
    --disable-libssp --disable-libatomic --disable-libitm --disable-lto --without-isl \
    --disable-analyzer --disable-gcov --disable-libvtv --disable-c++tools --disable-libcc1 \
    --disable-libstdcxx-filesystem-ts --disable-libstdcxx-backtrace
RUN make -j8 MAKEINFO=true \
    MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
    all-host all-target
RUN make -j1 MAKEINFO=true \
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
LABEL org.opencontainers.image.description="Temporary native GCC and G++ for x86_64 Linux with glibc"

COPY --from=build /src/target/ /target/
