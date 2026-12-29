ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl-1.1.24
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://musl.libc.org/releases/musl-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "1370c9a812b2cf2a7d92802510cca0058cc37e66a7bedd70051f0a34015022a3  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg
COPY --from=recipes /src/steps/musl-1.1.24/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
