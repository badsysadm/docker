ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=16-bs-gcc-4.7.4
ARG VERSION=4.7.4
ARG MPC_VERSION=1.2.1
ARG BINUTILS_VERSION=2.47
ARG SCHEME_TOOLS_VERSION=1.0
ARG MAKE_VERSION=4.4.1
ARG FLEX_VERSION=2.6.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/14-bs-mpc:${MPC_VERSION} AS mpc
FROM ${REGISTRY}/bin/bootstrap/11-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM ${REGISTRY}/bin/bootstrap/10-bs-make:${MAKE_VERSION} AS make
FROM ${REGISTRY}/bin/bootstrap/15-bs-flex:${FLEX_VERSION} AS flex
FROM scratch AS build
COPY --from=mpc /target/ /
COPY --from=binutils /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
COPY --from=make /target/usr/bin/make /tools/make
COPY --from=flex /target/usr/bin/flex /tools/flex
