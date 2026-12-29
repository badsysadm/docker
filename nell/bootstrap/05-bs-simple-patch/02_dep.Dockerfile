ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-simple-patch
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/01-bs-stage0:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS stage0-image
FROM ${REGISTRY}/bin/bootstrap/04-bs-mescc:0.28 AS mescc-image
FROM scratch AS build
COPY --from=mescc-image /target/ /
COPY --from=stage0-image /target/M2libc/ /M2libc/
COPY --from=src_image /src/steps/simple-patch-1.0/ /steps/simple-patch-1.0/
ENV PATH=/usr/bin M2LIBC_PATH=/M2libc
WORKDIR /tmp
WORKDIR /steps/simple-patch-1.0
