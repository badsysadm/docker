ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-0.9.26-1147-gee75a10c
ARG VERSION=0.9.26

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/vars.kaem", "/enter.kaem", "/pass.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Bootstrap TinyCC from MesCC and rebuild it with Mes libc"

COPY --from=build /usr/ /target/usr/
COPY --from=build /external/distfiles/mes-0.28.tar.gz /target/external/distfiles/mes-0.28.tar.gz
