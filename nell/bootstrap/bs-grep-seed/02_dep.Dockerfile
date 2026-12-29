ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-grep-seed
ARG VERSION=2.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tcc-static:0.9.27 AS tcc-static-image
FROM scratch AS build
COPY --from=tcc-static-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN cp /src/recipe/mk/main.mk Makefile
