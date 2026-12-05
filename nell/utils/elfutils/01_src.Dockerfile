ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=elfutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=0.196

RUN mkdir -p /src/elfutils && \
    wget --tries=3 -nv -O- "https://sourceware.org/pub/elfutils/${VERSION}/elfutils-${VERSION}.tar.bz2" 2>/tmp/elfutils-wget.err | \
    tar -xjf - -C /src/elfutils --strip-components=1 || { cat /tmp/elfutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
