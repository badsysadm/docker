ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=16-bs-mpc
ARG VERSION=1.2.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/15-bs-mpfr:4.1.0 AS mpfr-image
FROM scratch AS build
COPY --from=mpfr-image /target/ /
COPY --from=src_image /src/ /src/
