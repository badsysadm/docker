ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-checksum-transcriber-1.0
ARG VERSION=1.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
RUN ["/usr/bin/catm", "/build.kaem", "/env.kaem", "/pass.kaem"]
RUN ["/usr/bin/kaem", "--strict", "--file", "/build.kaem"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Compile checksum-transcriber with M2-Mesoplanet"

COPY --from=build /usr/ /target/usr/
COPY --from=build /M2libc/ /target/M2libc/
