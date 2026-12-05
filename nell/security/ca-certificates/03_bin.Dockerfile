ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ca-certificates
ARG VERSION=2026-11-05

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

RUN install -D -m 0644 \
    /src/ca-certificates/cacert.pem \
    /src/target/etc/ssl/certs/ca-certificates.crt

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Mozilla CA bundle for OpenSSL"

COPY --from=build /src/target/ /target/
