ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=07-bs-musl-1.2.5-tcc
ARG VERSION=1.2.5
ARG TCC_VERSION=0.9.27
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/06-bs-tcc-${TCC_VERSION}-mes:${TCC_VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=compiler /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
