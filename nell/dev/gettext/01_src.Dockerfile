ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gettext

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.0

RUN mkdir -p /src/gettext && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/gettext/gettext-${VERSION}.tar.xz" 2>/tmp/gettext-wget.err | \
    tar -xJf - -C /src/gettext --strip-components=1 || { cat /tmp/gettext-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
