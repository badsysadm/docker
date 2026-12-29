ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl
ARG VERSION=1.2.5

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gcc-seed:4.0.4 AS gcc-seed-image
FROM scratch AS build
COPY --from=gcc-seed-image /target/ /
COPY --from=src_image /src/ /src/
