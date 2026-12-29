ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-coreutils
ARG VERSION=5.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/22-bs-sed:4.0.9 AS sed-image
FROM scratch AS build
COPY --from=sed-image /target/ /
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
