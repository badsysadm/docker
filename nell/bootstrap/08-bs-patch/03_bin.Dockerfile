ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp
WORKDIR /tmp
WORKDIR /src/pkg
COPY build/Makefile /src/Makefile
RUN ["/usr/bin/make", "-j1", "-f", "/src/Makefile"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build patch with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
