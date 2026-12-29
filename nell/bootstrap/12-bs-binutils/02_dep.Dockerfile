ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=12-bs-binutils
ARG VERSION=2.30

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/11-bs-busybox:1.36.1 AS busybox-image
FROM scratch AS build
COPY --from=busybox-image /target/ /
COPY --from=src_image /src/ /src/
