ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=09-bs-m1
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/08-bs-hex2-1:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS hex2-1-image
FROM scratch AS build
COPY --from=hex2-1-image /target/ /
COPY --from=src_image /src/ /
