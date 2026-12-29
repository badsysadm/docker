ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-linux-headers
ARG VERSION=6.9.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/cross/bin:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
WORKDIR /src/pkg
RUN make -j1 ARCH=x86 HOSTLDFLAGS=-static headers
RUN find usr/include -type f ! -name '*.h' -delete && \
    mkdir -p /src/target/sysroot/usr && cp -r usr/include /src/target/sysroot/usr/

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Export x86 Linux userspace headers"

COPY --from=build /src/target/ /target/
