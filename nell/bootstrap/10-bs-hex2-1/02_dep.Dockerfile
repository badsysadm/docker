ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-hex2-1
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/09-bs-m1-0:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS m1-0-image
FROM scratch AS build
COPY --from=m1-0-image /target/ /
COPY --from=src_image /src/ /
