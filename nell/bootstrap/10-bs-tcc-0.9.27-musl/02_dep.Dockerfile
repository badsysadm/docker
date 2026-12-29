ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/09-bs-musl-1.2.5-tcc:1.2.5 AS tools
FROM scratch AS build
COPY --from=tools /target/ /
COPY --from=src_image /src/ /src/
COPY --from=src_image /src/pkg/include/ /usr/lib/tcc/include/
