ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=11-bs-binutils
ARG VERSION=2.47

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=tcc AR="tcc -ar" CFLAGS=-O2 MAKEINFO=true
ENV MAKE=/tools/make M4=/tools/m4
ENV lt_cv_sys_max_cmd_len=32768
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN /tools/patch /src/patches/_build.patch
WORKDIR /src/build
RUN ../pkg/configure --prefix=/usr --build=x86_64-linux-musl --libdir=/usr/lib \
    --disable-nls --disable-werror --disable-shared --enable-static \
    --disable-plugins --disable-gprof --disable-gprofng --disable-dependency-tracking \
    --without-zstd --disable-jansson --enable-deterministic-archives --enable-new-dtags --with-sysroot= --without-mmap
# В binutils/Makefile.in переменная am__EXEEXT_21 объединяет bfdtest1, bfdtest2 и gentestdlls.
RUN make -j1 MAKEINFO=true MAKEOVERRIDES='INFO_DEPS= man_MANS= am__EXEEXT_21=' \
    all-host all-target
RUN make -j1 MAKEINFO=true MAKEOVERRIDES='INFO_DEPS= man_MANS= am__EXEEXT_21=' \
    installdirs install-host install-target DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GNU Binutils with TinyCC for the GCC bootstrap"

COPY --from=build /src/target/usr/bin/ /target/usr/bin/
