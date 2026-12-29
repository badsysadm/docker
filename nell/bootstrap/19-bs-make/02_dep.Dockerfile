ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-make
ARG VERSION=3.82

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/18-bs-tcc-0.9.27-mes:0.9.27 AS tcc-0-9-27-mes-image
FROM scratch AS build
COPY --from=tcc-0-9-27-mes-image /target/ /
COPY --from=src_image /src/ /
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
