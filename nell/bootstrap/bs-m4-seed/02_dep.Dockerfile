ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-m4-seed
ARG VERSION=1.4.7

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-diffutils:2.7 AS diffutils-image
FROM scratch AS build
COPY --from=diffutils-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN cp /src/recipe/mk/main.mk Makefile
