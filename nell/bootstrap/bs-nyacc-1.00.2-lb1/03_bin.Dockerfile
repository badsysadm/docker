ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-nyacc-1.00.2-lb1
ARG VERSION=1.00.2-lb1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/pass.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Regenerate the Nyacc C parser using GNU Mes"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
COPY --from=build /external/distfiles/mes-0.28.tar.gz /target/external/distfiles/mes-0.28.tar.gz
