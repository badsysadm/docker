ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-gcc-4.0.4
ARG VERSION=4.0.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/21-bs-m4:1.4.7 AS m4-image
FROM ${REGISTRY}/bin/bootstrap/22-bs-binutils:2.30 AS binutils-image
FROM scratch AS build
COPY --from=m4-image /target/ /
COPY --from=binutils-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
