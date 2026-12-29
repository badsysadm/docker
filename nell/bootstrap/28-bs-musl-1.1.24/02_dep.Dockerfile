ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=28-bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/27-bs-diffutils:2.7 AS diffutils-image
FROM scratch AS build
COPY --from=diffutils-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
