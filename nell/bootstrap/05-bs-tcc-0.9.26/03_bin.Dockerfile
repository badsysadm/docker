ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-tcc-0.9.26
ARG VERSION=0.9.26

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/steps/mes-0.28/build/mes-0.28
ENV GUILE_LOAD_PATH=/steps/mes-0.28/build/mes-0.28/mes/module:/steps/mes-0.28/build/mes-0.28/module:/steps/mes-0.28/build/nyacc-1.00.2/module
ENV MES_ARENA=30000000 MES_MAX_ARENA=30000000
ENV MES_LIB=/steps/mes-0.28/build/mes-0.28/lib MES_SOURCE=/steps/mes-0.28/build/mes-0.28

WORKDIR /steps/tcc-0.9.26/build
COPY build/patch.scm /src/patch.scm
RUN ["/usr/bin/mes-m2", "/src/patch.scm"]
COPY build/mescc.scm /src/mescc.scm
RUN ["/usr/bin/mes-m2", "/src/mescc.scm"]

WORKDIR /steps/tcc-0.9.26/build/mes-0.28/lib
COPY build/libc.scm /src/libc.scm
RUN ["/usr/bin/mes-m2", "/src/libc.scm"]

WORKDIR /steps/tcc-0.9.26/build/mes-0.28
COPY build/runtime.scm /src/runtime.scm
RUN ["/usr/bin/mes-m2", "/src/runtime.scm"]

WORKDIR /steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c
COPY build/tcc.scm /src/tcc.scm
RUN ["/usr/bin/mes-m2", "/src/tcc.scm"]

WORKDIR /steps/tcc-0.9.26/build/mes-0.28
RUN ["/usr/bin/mes-m2", "/src/runtime.scm"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bootstrap TinyCC from MesCC and rebuild it with Mes libc"

COPY --from=build /usr/ /target/usr/
