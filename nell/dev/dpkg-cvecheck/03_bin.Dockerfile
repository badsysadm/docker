ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=dpkg-cvecheck
ARG VERSION=0.1.0

FROM ${REGISTRY}/dep/dev/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

WORKDIR /src/dpkg-cvecheck

RUN make install DESTDIR=/src/target

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Debian source package CVE verifier and vulnerability index"

COPY --from=build /src/target/ /target/
