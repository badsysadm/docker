ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-musl-1.2.5-gcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/tools:/usr/bin:/bin
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN CC="gcc -static" ./configure --host=x86_64-linux-musl --prefix=/usr --disable-shared --disable-wrapper
RUN make -j4 CROSS_COMPILE=
RUN make -j1 CROSS_COMPILE= DESTDIR=/src/target install-libs install-headers

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build the full bootstrap libc using GCC"

COPY --from=build /src/target/ /target/
