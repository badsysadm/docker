ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/03-bs-nyacc:1.00.2-lb1 AS nyacc-image
FROM scratch AS build
COPY --from=nyacc-image /target/ /
COPY --from=src_image /src/mescc.scm /usr/bin/mescc.scm
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
