ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bash
ARG VERSION=5.3

FROM ${REGISTRY}/src/usr/${NAME}:${VERSION} AS src_image
FROM scratch AS build
COPY --from=src_image /src/ /src/
