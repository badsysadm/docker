ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=debhelper

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=14.5

RUN mkdir -p /src/debhelper && \
    wget --tries=3 -nv -O- "https://deb.debian.org/debian/pool/main/d/debhelper/debhelper_${VERSION}.tar.xz" 2>/tmp/debhelper-wget.err | \
    tar -xJf - -C /src/debhelper --strip-components=1 || { cat /tmp/debhelper-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
