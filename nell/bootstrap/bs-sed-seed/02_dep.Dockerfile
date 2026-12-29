ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-sed-seed
ARG VERSION=4.0.9

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tar:1.12 AS tar-image
FROM scratch AS build
COPY --from=tar-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
