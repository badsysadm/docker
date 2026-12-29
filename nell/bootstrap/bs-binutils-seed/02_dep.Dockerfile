ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-binutils-seed
ARG VERSION=2.30

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-m4-seed:1.4.7 AS m4-seed-image
FROM scratch AS build
COPY --from=m4-seed-image /target/ /
COPY --from=src_image /src/ /src/
