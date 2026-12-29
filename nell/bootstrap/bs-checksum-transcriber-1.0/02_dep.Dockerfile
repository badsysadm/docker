ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-checksum-transcriber-1.0
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-stage0-45d90f5955b6:45d90f5955b6907dc6cdea9ebafce558359edcd3 AS stage0-45d90f5955b6-image
FROM scratch AS build
COPY --from=stage0-45d90f5955b6-image /target/ /
COPY --from=src_image /src/steps/checksum-transcriber-1.0/ /steps/checksum-transcriber-1.0/
COPY --from=src_image /src/pass.kaem /pass.kaem
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
