ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/simple-patch", "/steps/patch-2.5.9/pass1.kaem", "/src/patches/pass1-1.before", "/src/patches/pass1-1.after"]
RUN ["/usr/bin/simple-patch", "/steps/patch-2.5.9/pass1.kaem", "/src/patches/pass1-2.before", "/src/patches/pass1-2.after"]
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/steps/patch-2.5.9/pass1.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build patch with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
