ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mpfr-4.1.0
ARG VERSION=4.1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gmp-6.2.1:6.2.1 AS gmp-6-2-1-image
FROM scratch AS build
COPY --from=gmp-6-2-1-image /target/ /
COPY --from=src_image /src/ /src/
