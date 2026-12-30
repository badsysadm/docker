ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=12-bs-mpfr
ARG VERSION=4.1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/11-bs-gmp:6.2.1 AS gmp-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=gmp-image /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
