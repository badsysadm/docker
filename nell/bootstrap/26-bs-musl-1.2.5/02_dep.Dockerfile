ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=26-bs-musl-1.2.5
ARG VERSION=1.2.5

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/25-bs-gcc-4.0.4:4.0.4 AS gcc-4-0-4-image
FROM scratch AS build
COPY --from=gcc-4-0-4-image /target/ /
COPY --from=src_image /src/ /src/
