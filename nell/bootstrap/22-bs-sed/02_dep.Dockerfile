ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-sed
ARG VERSION=4.0.9

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/21-bs-make:3.82 AS make-image
FROM scratch AS build
COPY --from=make-image /target/ /
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
