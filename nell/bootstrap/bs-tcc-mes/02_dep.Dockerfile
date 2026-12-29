ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-mes
ARG VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-mescc:0.28 AS mescc-image
FROM scratch AS build
COPY --from=mescc-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
