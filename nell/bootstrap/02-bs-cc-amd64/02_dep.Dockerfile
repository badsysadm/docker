ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=02-bs-cc-amd64
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/01-bs-stage0-amd64:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS stage0-amd64-image
FROM scratch AS build
COPY --from=stage0-amd64-image /target/ /
COPY --from=src_image /src/ /
