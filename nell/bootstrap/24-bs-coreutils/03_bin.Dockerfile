ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=24-bs-coreutils
ARG VERSION=5.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/steps/coreutils-5.0/pass1.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build coreutils with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
