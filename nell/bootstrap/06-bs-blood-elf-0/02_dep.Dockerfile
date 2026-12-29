ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=06-bs-blood-elf-0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/05-bs-m2:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS m2-image
FROM scratch AS build
COPY --from=m2-image /target/ /
COPY --from=src_image /src/ /
