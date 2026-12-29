ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/22-bs-musl-1.1.24:1.1.24 AS tools
FROM scratch AS build
COPY --from=tools /target/ /
COPY --from=src_image /src/ /src/
COPY --from=src_image /src/pkg/include/ /usr/lib/tcc/include/
