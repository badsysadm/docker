ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-m4-1.4.7
ARG VERSION=1.4.7

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tcc-0.9.27-musl:0.9.27 AS tcc-0-9-27-musl-image
FROM scratch AS build
COPY --from=tcc-0-9-27-musl-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN cp /src/recipe/mk/main.mk Makefile
