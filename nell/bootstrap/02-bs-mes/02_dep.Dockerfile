ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=02-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/01-bs-stage0:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS stage0-image
FROM scratch AS build
COPY --from=stage0-image /target/usr/ /usr/
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
