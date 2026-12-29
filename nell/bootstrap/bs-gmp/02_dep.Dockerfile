ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gmp
ARG VERSION=6.2.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-bash:5.2.15 AS bash-image
FROM scratch AS build
COPY --from=bash-image /target/ /
COPY --from=src_image /src/ /src/
