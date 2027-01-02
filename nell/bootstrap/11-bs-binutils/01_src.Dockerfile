ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=11-bs-binutils
ARG VERSION=2.47

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://sourceware.org/pub/binutils/releases/binutils-${VERSION}.tar.xz" 2>/tmp/binutils-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/binutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
