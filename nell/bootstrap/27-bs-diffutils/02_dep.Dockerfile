ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=27-bs-diffutils
ARG VERSION=2.7

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/26-bs-gawk:3.0.4 AS gawk-image
FROM scratch AS build
COPY --from=gawk-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
