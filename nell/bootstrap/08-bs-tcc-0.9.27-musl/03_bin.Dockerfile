ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ARG VERSION
ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
WORKDIR /src/pkg
COPY debian/patches/ /src/patches/
RUN ["/tools/patch", \
    "/src/recipe/patches/dont-skip-weak-symbols-ar.patch", \
    "/src/recipe/patches/ignore-static-inside-array.patch", \
    "/src/recipe/patches/static-link.patch", \
    "/src/patches/_build.patch"]
COPY build/Makefile ./Makefile
RUN ["/tools/make", "-j1"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Retarget TinyCC to musl"

COPY --from=build /usr/ /target/usr/
