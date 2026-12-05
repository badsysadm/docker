ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=patch

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.8.1

RUN mkdir -p /src/patch && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/patch/patch-${VERSION}.tar.xz" 2>/tmp/patch-wget.err | \
    tar -xJf - -C /src/patch --strip-components=1 || { cat /tmp/patch-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
