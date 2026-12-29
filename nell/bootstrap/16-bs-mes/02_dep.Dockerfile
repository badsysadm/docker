ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=16-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/15-bs-simple-patch:1.0 AS simple-patch-image
FROM scratch AS build
COPY --from=simple-patch-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
