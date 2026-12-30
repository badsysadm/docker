ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools
ARG VERSION=1.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
WORKDIR /bootstrap/mes
COPY debian/patches/ /src/patches/
COPY build/Makefile /src/Makefile
RUN ["/usr/bin/mes-m2", "-s", "/tools/make", "-j1", "-f", "/src/Makefile", "all"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Scheme tools for bootstrap commands, unified diffs and Makefiles"

COPY --from=build /tools/ /target/tools/
COPY --from=build /usr/ /target/usr/
COPY --from=build /bootstrap/mes/ /target/bootstrap/mes/
