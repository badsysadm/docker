ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=findutils
ARG VERSION=4.11.0

FROM ${REGISTRY}/src/utils/${NAME}:${VERSION} AS src_image
FROM scratch AS build
COPY --from=src_image /src/ /src/
