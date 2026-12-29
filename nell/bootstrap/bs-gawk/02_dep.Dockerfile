ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gawk
ARG VERSION=5.3.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gcc-host:9.5.0 AS gcc-host-image
FROM scratch AS build
COPY --from=gcc-host-image /target/ /
COPY --from=src_image /src/ /src/
