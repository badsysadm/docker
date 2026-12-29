ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-stage0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/13-bs-kaem:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS kaem-image
FROM scratch AS build
COPY --from=kaem-image /target/ /
COPY --from=src_image /src/ /
