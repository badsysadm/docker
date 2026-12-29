ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mpc-1.2.1
ARG VERSION=1.2.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-mpfr-4.1.0:4.1.0 AS mpfr-4-1-0-image
FROM scratch AS build
COPY --from=mpfr-4-1-0-image /target/ /
COPY --from=src_image /src/ /src/
