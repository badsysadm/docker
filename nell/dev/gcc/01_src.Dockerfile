ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gcc

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=16.2.0

RUN mkdir -p /src/gcc && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/gcc/gcc-${VERSION}/gcc-${VERSION}.tar.xz" 2>/tmp/gcc-wget.err | \
    tar -xJf - -C /src/gcc --strip-components=1 || { cat /tmp/gcc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
