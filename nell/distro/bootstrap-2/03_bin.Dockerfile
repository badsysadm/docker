ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-2
ARG VERSION=1.0

FROM ${REGISTRY}/dep/distro/${NAME}:${VERSION} AS dep_image
FROM ${REGISTRY}/distro/build:latest AS build

COPY --from=dep_image /src/bash/bin/bash /src/target/bin/
COPY --from=dep_image /src/findutils/usr/bin/find /src/target/usr/bin/
COPY --from=dep_image /src/findutils/usr/bin/xargs /src/target/usr/bin/

RUN ln -s bash /src/target/bin/sh

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="GNU Findutils and Bash for bootstrap-2"

COPY --from=build /src/target/ /target/
