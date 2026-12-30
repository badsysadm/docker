ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27
ARG MUSL_VERSION=1.2.5
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/07-bs-musl-${MUSL_VERSION}-tcc:${MUSL_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=libc /target/ /
COPY --from=src_image /src/ /src/
COPY --from=src_image /src/pkg/include/ /usr/lib/tcc/include/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
