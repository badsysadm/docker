ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libxml2

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.15.4

RUN install -d /src/libxml2 && \
    wget --tries=3 -nv -O- "https://download.gnome.org/sources/libxml2/${VERSION%.*}/libxml2-${VERSION}.tar.xz" 2>/tmp/libxml2-wget.err | \
    tar -xJf - -C /src/libxml2 --strip-components=1 || { cat /tmp/libxml2-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
