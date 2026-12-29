ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mes-0.28
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-simple-patch-1.0:1.0 AS simple-patch-1-0-image
FROM scratch AS build
COPY --from=simple-patch-1-0-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
