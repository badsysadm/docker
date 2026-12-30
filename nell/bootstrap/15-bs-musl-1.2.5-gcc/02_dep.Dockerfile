ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=15-bs-musl-1.2.5-gcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/14-bs-gcc-4.7.4:4.7.4 AS gcc-4-7-4-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=gcc-4-7-4-image /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
