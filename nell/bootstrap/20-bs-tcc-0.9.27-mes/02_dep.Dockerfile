ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/19-bs-tcc-0.9.26:0.9.26 AS tcc-0-9-26-image
FROM scratch AS build
COPY --from=tcc-0-9-26-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
COPY restore.S /restore.S
