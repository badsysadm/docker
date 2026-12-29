ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=31-bs-binutils
ARG VERSION=2.30

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/30-bs-m4:1.4.7 AS m4-image
FROM scratch AS build
COPY --from=m4-image /target/ /
COPY --from=src_image /src/ /src/
