ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-simple-patch
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-checksum:1.0 AS checksum-image
FROM scratch AS build
COPY --from=checksum-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
