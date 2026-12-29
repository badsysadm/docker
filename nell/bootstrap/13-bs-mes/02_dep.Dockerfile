ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=13-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/12-bs-simple-patch:1.0 AS simple-patch-image
FROM scratch AS build
COPY --from=simple-patch-image /target/ /
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
