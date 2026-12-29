ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-diffutils-2.7
ARG VERSION=2.7

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-gawk-3.0.4:3.0.4 AS gawk-3-0-4-image
FROM scratch AS build
COPY --from=gawk-3-0-4-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN cp /src/recipe/mk/main.mk Makefile
RUN touch config.h
RUN sed -i 's/ alloca / /g;s/-DHAVE_FORK=1/-DHAVE_FORK=1 -Dvfork=fork -DHAVE_STRING_H=1/' Makefile
