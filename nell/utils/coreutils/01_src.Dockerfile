ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=coreutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=9.13

RUN mkdir -p /src/coreutils /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/coreutils/coreutils-${VERSION}.tar.xz" 2>/tmp/coreutils-wget.err | \
    tar -xJf - -C /src/coreutils --strip-components=1 || { cat /tmp/coreutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
