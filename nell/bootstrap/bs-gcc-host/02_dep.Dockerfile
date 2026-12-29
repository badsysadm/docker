ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-host
ARG VERSION=9.5.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gcc-cxx:4.7.4 AS gcc-cxx-image
FROM scratch AS build
COPY --from=gcc-cxx-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN sed -i 's@\.\./lib64@../lib@' gcc/config/i386/t-linux64
