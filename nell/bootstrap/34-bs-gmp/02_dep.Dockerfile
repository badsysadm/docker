ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=34-bs-gmp
ARG VERSION=6.2.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/32-bs-gcc-4.0.4:4.0.4 AS gcc-4-0-4-image
FROM ${REGISTRY}/bin/bootstrap/33-bs-musl-1.2.5:1.2.5 AS musl-1-2-5-image
FROM scratch AS build
COPY --from=gcc-4-0-4-image /target/ /
COPY --from=musl-1-2-5-image /target/ /
COPY --from=src_image /src/ /src/
