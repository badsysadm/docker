ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=glib

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.91.0

RUN mkdir -p /src/glib && \
    wget --tries=3 -nv -O- "https://download.gnome.org/sources/glib/${VERSION%.*}/glib-${VERSION}.tar.xz" 2>/tmp/glib-wget.err | \
    tar -xJf - -C /src/glib --strip-components=1 || { cat /tmp/glib-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
