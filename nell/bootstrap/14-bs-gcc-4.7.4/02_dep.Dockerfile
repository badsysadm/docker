ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-gcc-4.7.4
ARG VERSION=4.7.4
ARG MPC_VERSION=1.2.1
ARG BINUTILS_VERSION=2.30
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/13-bs-mpc:${MPC_VERSION} AS mpc
FROM ${REGISTRY}/bin/bootstrap/10-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=mpc /target/ /
COPY --from=binutils /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
