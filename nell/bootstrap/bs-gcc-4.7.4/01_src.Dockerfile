ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-4.7.4
ARG VERSION=4.7.4

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/src/bootstrap/bs-binutils-2.30:2.30 AS binutils_source
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/gcc/gcc-${VERSION}/gcc-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "92e61c6dc3a0a449e62d72a38185fda550168a86702dea07125ebd3ec3996282  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg
COPY --from=recipes /src/steps/gcc-4.7.4/patches/ /src/recipe/patches/
COPY --from=binutils_source /src/pkg/config.sub /src/config.sub

FROM scratch
COPY --from=fetch /src/ /src/
