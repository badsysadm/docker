ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=21-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /steps/patch-2.5.9/build/patch-2.5.9
RUN ["/usr/bin/cp", "../../mk/main.mk", "Makefile"]
RUN ["/usr/bin/catm", "config.h"]
RUN ["/usr/bin/catm", "patchlevel.h"]
RUN ["/usr/bin/make", "-f", "Makefile", "PREFIX=/usr"]
RUN ["/usr/bin/cp", "patch", "/usr/bin/patch"]
RUN ["/usr/bin/chmod", "755", "/usr/bin/patch"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build patch with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
