ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=25-bs-bash
ARG VERSION=2.05b

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/24-bs-coreutils:5.0 AS coreutils-image
FROM scratch AS build
COPY --from=coreutils-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
