ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=18-bs-gcc-9.5.0
ARG VERSION=9.5.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
ENV CFLAGS="-O1 -g0" CXXFLAGS="-O1 -g0"
ENV CFLAGS_FOR_TARGET="-O1 -g0" CXXFLAGS_FOR_TARGET="-O1 -g0"
ENV CC=gcc CXX=g++ LDFLAGS="-static" MAKEINFO=true
ENV GMP_LIBS="-lmpc -lmpfr -lgmp /usr/lib/tcc/libtcc1.a"
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN /tools/patch /src/patches/_build.patch
WORKDIR /src/build
RUN LIBS="${GMP_LIBS}" ../pkg/configure --prefix=/usr --build=x86_64-linux-musl --disable-shared --with-specs='-static' --disable-threads \
    --enable-languages=c,c++ --disable-libstdcxx-pch --disable-bootstrap --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl \
    --disable-gcov --disable-libcc1 --disable-libstdcxx-filesystem-ts
RUN make -j8 HOST_GMPLIBS="${GMP_LIBS}" \
    MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
    MAKEINFO=true all-gcc all-target-libgcc all-target-libstdc++-v3
RUN previous=$(gcc -dumpversion) && \
    make -j1 HOST_GMPLIBS="${GMP_LIBS}" \
        MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
        MAKEINFO=true install-gcc install-target-libgcc install-target-libstdc++-v3 && \
    rm -rf /usr/bin/*-gcc-"${previous:?}" /usr/lib/gcc/*/"$previous" \
        /usr/libexec/gcc/*/"$previous" /usr/include/c++/"$previous" \
        /usr/share/gcc-"$previous" /usr/share/info /usr/share/man /usr/share/doc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build a C++14 compiler for native GCC"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/ /target/bin/
