ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-2
ARG VERSION=1.0

FROM ${REGISTRY}/dep/distro/${NAME}:${VERSION} AS build

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Findutils for the bootstrap-2 build trial"

COPY --from=build /src/findutils/usr/bin/find /target/usr/bin/find
COPY --from=build /src/findutils/usr/bin/xargs /target/usr/bin/xargs
