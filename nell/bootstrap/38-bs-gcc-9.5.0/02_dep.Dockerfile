ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=38-bs-gcc-9.5.0
ARG VERSION=9.5.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/37-bs-gcc-4.7.4:4.7.4 AS gcc-4-7-4-image
FROM scratch AS build
COPY --from=gcc-4-7-4-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
