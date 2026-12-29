ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-oyacc
ARG VERSION=6.6

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-coreutils-seed:5.0 AS coreutils-seed-image
FROM scratch AS build
COPY --from=coreutils-seed-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
