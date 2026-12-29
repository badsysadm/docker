ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=01-bs-stage0-amd64
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM scratch AS build
COPY --from=src_image /src/hex0-seed /hex0-seed
COPY --from=src_image /src/AMD64/ /AMD64/
