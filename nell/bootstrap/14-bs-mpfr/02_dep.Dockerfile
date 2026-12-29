ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-mpfr
ARG VERSION=4.1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/13-bs-gmp:6.2.1 AS gmp-image
FROM scratch AS build
COPY --from=gmp-image /target/ /
COPY --from=src_image /src/ /src/
