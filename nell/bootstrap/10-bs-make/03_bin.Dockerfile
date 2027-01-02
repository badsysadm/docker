ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-make
ARG VERSION=4.4.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
ENV CC=tcc LD=tcc AR="tcc -ar" CFLAGS=-O2 LDFLAGS=-static
WORKDIR /tmp
WORKDIR /src/pkg
RUN touch aclocal.m4 && \
    touch configure src/config.h.in Makefile.in lib/Makefile.in doc/Makefile.in
# Проверка -Wno-error в gnulib вызывает wc, которого нет в BusyBox профиля 09.
RUN gl_cv_cc_wallow=-Wno-error ./configure --build=x86_64-linux-musl --prefix=/usr \
    --disable-nls --disable-load --without-guile --disable-dependency-tracking
RUN sh build.sh
RUN ./make -j1 install-exec DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static GNU Make with TinyCC and musl for GCC bootstrap"

COPY --from=build /src/target/usr/bin/make /target/usr/bin/make
