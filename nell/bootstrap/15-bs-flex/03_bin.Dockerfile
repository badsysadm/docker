ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=15-bs-flex
ARG VERSION=2.6.4

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
ENV CC=tcc CC_FOR_BUILD=tcc LD=tcc AR="tcc -ar" RANLIB=true
ENV CXXCPP="tcc -E -x c" CFLAGS=-O2 LDFLAGS=-static
RUN ./configure --build=x86_64-linux-musl --prefix=/usr \
    --disable-bootstrap --disable-libfl --disable-nls
RUN make -C src -j1 -o Makefile.in -o ../configure -o config.h.in \
    -o scan.c -o parse.c -o skel.c install-binPROGRAMS DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build static Flex with TinyCC and musl for GCC bootstrap"

COPY --from=build /src/target/usr/bin/flex /target/usr/bin/flex
