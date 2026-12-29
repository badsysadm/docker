ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-coreutils-seed
ARG VERSION=5.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-bzip2:1.0.8 AS bzip2-image
FROM scratch AS build
COPY --from=bzip2-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
