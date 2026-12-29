ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-m4-1.4.7
ARG VERSION=1.4.7

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/m4/m4-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "a88f3ddaa7c89cf4c34284385be41ca85e9135369c333fdfa232f3bf48223213  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg
COPY --from=recipes /src/steps/m4-1.4.7/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
