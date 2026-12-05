ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=m4

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.4.21

RUN mkdir -p /src/m4 && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/m4/m4-${VERSION}.tar.xz" 2>/tmp/m4-wget.err | \
    tar -xJf - -C /src/m4 --strip-components=1 || { cat /tmp/m4-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
