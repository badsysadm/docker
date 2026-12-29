ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-gmp
ARG VERSION=6.2.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/12-bs-busybox:1.36.1 AS busybox-image
FROM ${REGISTRY}/bin/bootstrap/13-bs-binutils:2.30 AS binutils-image
FROM scratch AS build
COPY --from=busybox-image /target/ /
COPY --from=binutils-image /target/ /
COPY --from=src_image /src/ /src/
