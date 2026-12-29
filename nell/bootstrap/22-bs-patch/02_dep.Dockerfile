ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/21-bs-make:3.82 AS make-image
FROM scratch AS build
COPY --from=make-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
