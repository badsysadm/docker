ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-tcc-0.9.26
ARG VERSION=0.9.26
ARG MESCC_VERSION=0.28
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/04-bs-mescc:${MESCC_VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=compiler /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/bootstrap/mes/include/ /src/mes/include/
COPY --from=scheme /target/bootstrap/mes/lib/ /src/mes/lib/
COPY --from=scheme /target/tools/ /tools/
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
