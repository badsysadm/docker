ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-patch-2.5.9
ARG VERSION=2.5.9

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-make-3.82:3.82 AS make-3-82-image
FROM scratch AS build
COPY --from=make-3-82-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
