ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-grep-2.4
ARG VERSION=2.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-bash-2.05b:2.05b AS bash-2-05b-image
FROM scratch AS build
COPY --from=bash-2-05b-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN cp /src/recipe/mk/main.mk Makefile
