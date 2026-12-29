ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-make
ARG VERSION=4.4.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-findutils:4.2.33 AS findutils-image
FROM scratch AS build
COPY --from=findutils-image /target/ /
COPY --from=src_image /src/ /src/
