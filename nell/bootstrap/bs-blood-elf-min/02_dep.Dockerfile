ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-blood-elf-min
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-m2-min:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS m2-min-image
FROM scratch AS build
COPY --from=m2-min-image /target/ /
COPY --from=src_image /src/ /
