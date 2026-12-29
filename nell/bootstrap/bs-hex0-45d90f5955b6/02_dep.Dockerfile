ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-hex0-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM scratch AS build
COPY --from=src_image /src/ /
