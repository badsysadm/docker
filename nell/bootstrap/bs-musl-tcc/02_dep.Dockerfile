ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl-tcc
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tcc-musl:0.9.27 AS tcc-musl-image
FROM scratch AS build
COPY --from=tcc-musl-image /target/ /
COPY --from=src_image /src/ /src/
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN patch -Np1 -i /src/recipe/patches/makefile.patch && \
    patch -Np1 -i /src/recipe/patches/madvise_preserve_errno.patch
RUN rm -rf src/complex
