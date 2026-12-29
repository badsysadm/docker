ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-hex2-link
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-m1-min:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS m1-min-image
FROM scratch AS build
COPY --from=m1-min-image /target/ /
COPY --from=src_image /src/ /
