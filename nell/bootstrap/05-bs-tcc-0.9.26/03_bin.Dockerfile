ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-tcc-0.9.26
ARG VERSION=0.9.26

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/bootstrap/mes
ENV GUILE_LOAD_PATH=/bootstrap/mes/mes/module:/bootstrap/mes/module:/bootstrap/nyacc/module
ENV MES_ARENA=30000000 MES_MAX_ARENA=30000000
ENV MES_LIB=/bootstrap/mes/lib MES_SOURCE=/bootstrap/mes

ARG VERSION
WORKDIR /src
COPY debian/patches/_build.patch /src/patches/_build.patch
RUN ["/tools/mes-m2", "/tools/patch.scm", "/src/patches/_build.patch"]
COPY build/Makefile /src/Makefile
RUN ["/tools/make", "-j1"]

COPY debian/patches/_mes.patch /src/patches/_mes.patch
RUN ["/tools/mes-m2", "/tools/patch.scm", "/src/patches/_mes.patch"]

WORKDIR /src/mes/lib
COPY build/libc.mk /src/libc.mk
RUN ["/tools/make", "-j1", "-f", "/src/libc.mk"]

WORKDIR /src/mes
COPY build/runtime.mk /src/runtime.mk
RUN ["/tools/make", "-j1", "-f", "/src/runtime.mk", "CC=tcc-mes", "initial"]

WORKDIR /src/tcc
COPY build/tcc.mk /src/tcc.mk
RUN ["/tools/make", "-j1", "-f", "/src/tcc.mk", "initial"]

WORKDIR /src/mes
RUN ["/tools/make", "-j1", "-f", "/src/runtime.mk", "CC=tcc", "runtime"]

WORKDIR /src/tcc
RUN ["/tools/make", "-j1", "-f", "/src/tcc.mk", "relink"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bootstrap TinyCC from MesCC and rebuild it with Mes libc"

COPY --from=build /usr/bin/tcc-bootstrap /usr/bin/catm /usr/bin/mkdir /usr/bin/cp /usr/bin/chmod /usr/bin/rm /target/usr/bin/
COPY --from=build /usr/include/mes/ /target/usr/include/mes/
COPY --from=build /usr/lib/mes/ /target/usr/lib/mes/
