ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-gcc-15.2.0
ARG VERSION=15.2.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/16-bs-gcc-9.5.0:9.5.0 AS gcc-9-5-0-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=gcc-9-5-0-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
