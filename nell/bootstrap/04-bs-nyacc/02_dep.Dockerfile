ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-nyacc
ARG VERSION=1.00.2-lb1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/02-bs-mes:0.28 AS mes-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=mes-image /target/ /
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
COPY --from=scheme /target/run.scm /steps/mes-0.28/build/run.scm
