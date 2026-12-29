ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bash
ARG VERSION=5.2.15

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-make:4.4.1 AS make-image
FROM scratch AS build
COPY --from=make-image /target/ /
COPY --from=src_image /src/ /src/
