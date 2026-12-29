ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/07-bs-patch:2.5.9 AS patch-image
FROM scratch AS build
COPY --from=patch-image /target/ /
COPY --from=src_image /src/ /src/
