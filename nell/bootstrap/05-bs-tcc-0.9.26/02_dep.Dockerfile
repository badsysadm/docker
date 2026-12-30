ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-tcc-0.9.26
ARG VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/04-bs-mescc:0.28 AS mescc-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=mescc-image /target/ /
COPY --from=src_image /src/ /src/
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
COPY va.h /va.h
COPY --from=scheme /target/bootstrap/mes/include/ /src/mes/include/
COPY --from=scheme /target/bootstrap/mes/lib/ /src/mes/lib/
COPY --from=scheme /target/tools/ /tools/
