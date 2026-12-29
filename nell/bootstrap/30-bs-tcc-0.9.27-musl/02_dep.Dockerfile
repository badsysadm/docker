ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=30-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/29-bs-musl-1.1.24:1.1.24 AS musl-1-1-24-image
FROM scratch AS build
COPY --from=musl-1-1-24-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
