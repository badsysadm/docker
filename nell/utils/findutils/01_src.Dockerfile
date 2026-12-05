ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=findutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.11.0

RUN mkdir -p /src/findutils /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/findutils/findutils-${VERSION}.tar.xz" 2>/tmp/findutils-wget.err | \
    tar -xJf - -C /src/findutils --strip-components=1 || { cat /tmp/findutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
