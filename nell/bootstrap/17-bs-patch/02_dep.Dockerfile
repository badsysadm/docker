ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/16-bs-tcc-0.9.26:0.9.26 AS tcc-0-9-26-image
FROM scratch AS build
COPY --from=tcc-0-9-26-image /target/ /
COPY --from=src_image /src/ /src/
WORKDIR /tmp
WORKDIR /
