ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/02-bs-mes:0.28 AS mes-image
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:1.0 AS scheme
FROM scratch AS build
COPY --from=mes-image /target/ /
COPY --from=mes-image /target/bootstrap/mes/module/mescc.scm /usr/bin/mescc.scm
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
COPY --from=scheme /target/ /tools/
COPY --from=scheme /target/mes-m2 /usr/bin/mes-m2
COPY --from=scheme /target/mes-m2 /bootstrap/mes/bin/mes-m2
COPY --from=scheme /target/setenv.c /bootstrap/mes/lib/posix/setenv.c
