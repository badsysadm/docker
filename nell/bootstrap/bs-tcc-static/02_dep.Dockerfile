ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-static
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-bash-seed:2.05b AS bash-seed-image
FROM scratch AS build
COPY --from=bash-seed-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN set -e; for file in /src/recipe/patches/*.patch; do patch -Np1 -i "$file"; done
RUN touch config.h
