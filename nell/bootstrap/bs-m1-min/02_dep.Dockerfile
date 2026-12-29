ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-m1-min
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-blood-elf-min:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS blood-elf-min-image
FROM scratch AS build
COPY --from=blood-elf-min-image /target/ /
COPY --from=src_image /src/ /
