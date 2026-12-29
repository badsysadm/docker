ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gzip
ARG VERSION=1.2.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-patch:2.5.9 AS patch-image
FROM scratch AS build
COPY --from=patch-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
