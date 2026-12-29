ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-findutils
ARG VERSION=4.2.33

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gcc-seed:4.0.4 AS gcc-seed-image
FROM ${REGISTRY}/bin/bootstrap/bs-musl:1.2.5 AS musl-image
FROM scratch AS build
COPY --from=gcc-seed-image /target/ /
COPY --from=musl-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
COPY patches/ /src/patches/
RUN patch -s -Np1 -i /src/patches/_build.patch
