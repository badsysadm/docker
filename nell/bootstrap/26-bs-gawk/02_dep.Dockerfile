ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=26-bs-gawk
ARG VERSION=3.0.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/25-bs-grep:2.4 AS grep-image
FROM scratch AS build
COPY --from=grep-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
