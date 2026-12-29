ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gmp-6.2.1
ARG VERSION=6.2.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-findutils-4.2.33:4.2.33 AS findutils-4-2-33-image
FROM scratch AS build
COPY --from=findutils-4-2-33-image /target/ /
COPY --from=src_image /src/ /src/
