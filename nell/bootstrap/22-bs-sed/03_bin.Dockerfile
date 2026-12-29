ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-sed
ARG VERSION=4.0.9

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /steps/sed-4.0.9/build/sed-4.0.9
RUN ["/usr/bin/cp", "../../mk/main.mk", "Makefile"]
RUN ["/usr/bin/catm", "config.h"]
RUN ["/usr/bin/make", "-f", "Makefile", "LIBC=mes"]
RUN ["/usr/bin/cp", "sed/sed", "/usr/bin/sed"]
RUN ["/usr/bin/chmod", "755", "/usr/bin/sed"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build sed with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
