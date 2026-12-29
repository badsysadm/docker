ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=06-bs-make
ARG VERSION=3.82

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/05-bs-tcc-0.9.26:0.9.26 AS tcc-0-9-26-image
FROM scratch AS build
COPY --from=tcc-0-9-26-image /target/ /
COPY --from=src_image /src/ /src/
