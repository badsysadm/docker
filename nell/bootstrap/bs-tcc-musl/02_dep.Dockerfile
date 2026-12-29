ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-musl-seed:1.1.24 AS musl-seed-image
FROM scratch AS build
COPY --from=musl-seed-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for file in /src/recipe/patches/*.patch; do patch -Np1 -i "$file"; done
RUN touch config.h
