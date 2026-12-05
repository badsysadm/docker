ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=binutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.47

RUN mkdir -p /src/binutils && \
    wget --tries=3 -nv -O- "https://sourceware.org/pub/binutils/releases/binutils-${VERSION}.tar.xz" 2>/tmp/binutils-wget.err | \
    tar -xJf - -C /src/binutils --strip-components=1 || { cat /tmp/binutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
