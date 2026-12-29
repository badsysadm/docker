ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=01-bs-stage0
ARG VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM scratch AS build
COPY --from=src_image /src/ /
