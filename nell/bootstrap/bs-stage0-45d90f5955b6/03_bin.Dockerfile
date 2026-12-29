ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-stage0-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
WORKDIR /
RUN ["/AMD64/bin/kaem", "--verbose", "--strict", "--file", "./AMD64/kaem.run"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Rebuild M2-Planet and build mescc-tools-extra"

COPY --from=build /AMD64/bin/ /target/usr/bin/
COPY --from=build /M2libc/ /target/M2libc/
