ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=09a-bs-make
ARG VERSION=4.4.1
ARG BUSYBOX_VERSION=1.36.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/09-bs-busybox:${BUSYBOX_VERSION} AS busybox
FROM scratch AS build
COPY --from=busybox /target/ /
COPY --from=src_image /src/ /src/
