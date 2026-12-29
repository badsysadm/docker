ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gawk-seed
ARG VERSION=3.0.4

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-grep-seed:2.4 AS grep-seed-image
FROM scratch AS build
COPY --from=grep-seed-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN cp /src/recipe/mk/main.mk Makefile
RUN touch awktab.c
RUN sed -i 's/-DC_ALLOCA=1/-DHAVE_ALLOCA_H=1/;s/HAVE_STRNCASECMP/HAVE_STRCHR/;s/GAWK_SRC = alloca /GAWK_SRC = /' Makefile
