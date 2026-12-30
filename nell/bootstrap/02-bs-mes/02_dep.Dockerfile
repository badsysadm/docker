ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=02-bs-mes
ARG VERSION=0.28
ARG STAGE0_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/01-bs-stage0:${STAGE0_VERSION} AS stage0
FROM scratch AS build
COPY --from=stage0 /target/usr/ /usr/
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
