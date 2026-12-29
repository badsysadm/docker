ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=07-bs-m1-0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/06-bs-blood-elf-0:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS blood-elf-0-image
FROM scratch AS build
COPY --from=blood-elf-0-image /target/ /
COPY --from=src_image /src/ /
