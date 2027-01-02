ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-1
ARG VERSION=1.0

FROM ${REGISTRY}/bin/distro/${NAME}:${VERSION} AS bootstrap

FROM scratch AS build
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="build"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="NELL build environment from ${NAME}"

COPY --from=bootstrap /target/ /
ENV PATH=/usr/bin:/bin LC_ALL=C CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src
