ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=09-bs-musl-1.2.5-tcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/08-bs-tcc-0.9.27-mes:0.9.27 AS tools
FROM scratch AS build
COPY --from=tools /target/ /
COPY --from=src_image /src/ /src/
