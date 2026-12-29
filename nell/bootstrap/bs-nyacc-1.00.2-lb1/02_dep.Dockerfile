ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-nyacc-1.00.2-lb1
ARG VERSION=1.00.2-lb1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-mes-0.28:0.28 AS mes-0-28-image
FROM scratch AS build
COPY --from=mes-0-28-image /target/ /
COPY --from=src_image /src/ /
COPY env.kaem /env.kaem
WORKDIR /tmp
WORKDIR /usr/include/mes
WORKDIR /usr/lib/mes
WORKDIR /
