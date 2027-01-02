ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-gcc-4.7.4
ARG VERSION=4.7.4

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN /tools/patch /src/recipe/patches/000[2-8]-*.patch \
    /src/patches/_build.patch /src/patches/_stamp-bits.patch
RUN cp /src/config.sub ./config.sub
RUN touch gcc/configure
RUN ar rc /usr/lib/libm.a
RUN cd /tmp && ar x /usr/lib/tcc/libtcc1.a va_list.o && ar rcs /usr/lib/libc.a va_list.o
ENV CC=tcc CC_FOR_BUILD=tcc CFLAGS=-DHAVE_ALLOCA_H CFLAGS_FOR_BUILD=-DHAVE_ALLOCA_H
ENV CFLAGS_FOR_TARGET="-O2 -g0"
ENV LDFLAGS="-static" MAKEINFO=true
WORKDIR /src/build
RUN gcc_cv_libc_provides_ssp=yes gcc_cv_target_dl_iterate_phdr=yes ../pkg/configure --prefix=/usr --build=x86_64-linux-musl --disable-shared --with-specs='-static' --disable-build-with-cxx --disable-threads \
    --enable-languages=c,c++ --disable-libstdcxx-pch --disable-bootstrap --disable-multilib \
    --disable-nls --disable-werror --disable-libsanitizer --disable-libquadmath \
    --disable-libgomp --disable-libssp --disable-libatomic --disable-libitm \
    --disable-libvtv --disable-lto --without-isl
RUN make -j4 MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
    MAKEINFO=true all-gcc all-target-libgcc all-target-libstdc++-v3
RUN make -j1 MAKEOVERRIDES='MULTILIB_OSDIRNAMES=m64=../lib INSTALL_HEADERS_DIR=install-headers-cp LIBGCC2_DEBUG_CFLAGS=-g0' \
    MAKEINFO=true install-gcc install-target-libgcc install-target-libstdc++-v3
RUN rm -rf /usr/share/info /usr/share/man /usr/share/doc

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build the first GNU C++ compiler with GCC in C mode"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/ /target/bin/
