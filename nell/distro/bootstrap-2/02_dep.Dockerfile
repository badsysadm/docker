ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-2
ARG VERSION=1.0
ARG FINDUTILS_VERSION=4.11.0
ARG BASH_VERSION=5.3

FROM ${REGISTRY}/bin/utils/findutils:${FINDUTILS_VERSION} AS findutils
FROM ${REGISTRY}/bin/usr/bash:${BASH_VERSION} AS bash
FROM ${REGISTRY}/src/distro/${NAME}:${VERSION} AS build
COPY --from=findutils /target/ /src/findutils/
COPY --from=bash /target/ /src/bash/
