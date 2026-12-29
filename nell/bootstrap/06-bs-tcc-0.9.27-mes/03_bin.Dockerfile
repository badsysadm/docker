ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=06-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ARG VERSION
ENV PATH=/usr/bin TMPDIR=/tmp
WORKDIR /tmp
WORKDIR /src/pkg
COPY debian/patches /src/patches/
RUN ["/tools/mes-m2", "/tools/patch.scm", \
    "/src/recipe/patches/dont-skip-weak-symbols-ar.patch", \
    "/src/recipe/patches/ignore-static-inside-array.patch", \
    "/src/patches/_build.patch"]
COPY build/Makefile /src/Makefile
RUN ["/tools/make", "-j1", "-f", "/src/Makefile"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build TinyCC with the Mes C library from TinyCC 0.9.26"

COPY --from=build /usr/ /target/usr/
