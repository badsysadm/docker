ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=13-bs-mpfr
ARG VERSION=4.1.0
ARG GMP_VERSION=6.2.1
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/12-bs-gmp:${GMP_VERSION} AS gmp
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=gmp /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
