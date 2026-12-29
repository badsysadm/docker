ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/19-bs-make:3.82 AS tools
FROM scratch AS build
COPY --from=tools /target/ /
COPY --from=src_image /src/ /src/
