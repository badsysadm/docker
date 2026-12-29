ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-4.7.4
ARG VERSION=4.7.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-mpc-1.2.1:1.2.1 AS mpc-1-2-1-image
FROM scratch AS build
COPY --from=mpc-1-2-1-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for file in /src/recipe/patches/000[1-8]-*.patch; do patch -s -Np1 -i "$file"; done
RUN cp /src/config.sub ./config.sub
RUN touch gcc/configure

RUN sed -i 's@\.\./lib64@../lib@' gcc/config/i386/t-linux64
