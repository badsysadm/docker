ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=09-bs-busybox
ARG VERSION=1.36.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp LC_ALL=C KCONFIG_NOTIMESTAMP=1
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
COPY src/generate.c /src/generate.c
COPY config/allno.config /src/pkg/allno.config
COPY src/common_bufsiz.h /src/pkg/include/common_bufsiz.h
RUN ["/tools/patch", "/src/patches/_build.patch"]
COPY build/Makefile ./Makefile
RUN ["/tools/make", "-j1"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build BusyBox with TinyCC and musl"

COPY --from=build /usr/ /target/usr/
COPY --from=build /src/target/bin/ /target/bin/
