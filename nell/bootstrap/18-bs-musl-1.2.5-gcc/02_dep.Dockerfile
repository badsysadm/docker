ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=18-bs-musl-1.2.5-gcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/17-bs-gcc-4.7.4:4.7.4 AS gcc-4-7-4-image
FROM scratch AS build
COPY --from=gcc-4-7-4-image /target/ /
COPY --from=src_image /src/ /src/
