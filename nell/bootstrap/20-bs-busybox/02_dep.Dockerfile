ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-busybox
ARG VERSION=1.36.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/19-bs-tcc-0.9.27-musl:0.9.27 AS tcc-0-9-27-musl-image
FROM scratch AS build
COPY --from=tcc-0-9-27-musl-image /target/ /
COPY --from=src_image /src/ /src/
