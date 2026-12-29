ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=41-bs-gcc-15.2.0
ARG VERSION=15.2.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/40-bs-gcc-9.5.0:9.5.0 AS gcc-9-5-0-image
FROM scratch AS build
COPY --from=gcc-9-5-0-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN sed -i 's@\.\./lib64@../lib@' gcc/config/i386/t-linux64
