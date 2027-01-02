ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-mpc
ARG VERSION=1.2.1
ARG MPFR_VERSION=4.1.0
ARG SCHEME_TOOLS_VERSION=1.0
ARG MAKE_VERSION=4.4.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/13-bs-mpfr:${MPFR_VERSION} AS mpfr
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM ${REGISTRY}/bin/bootstrap/10-bs-make:${MAKE_VERSION} AS make
FROM scratch AS build
COPY --from=mpfr /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
COPY --from=make /target/usr/bin/make /tools/make
