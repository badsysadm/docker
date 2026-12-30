ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=06-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/05-bs-tcc-0.9.26:0.9.26 AS tcc-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=tcc-image /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
