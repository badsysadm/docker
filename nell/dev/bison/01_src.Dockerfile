ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bison

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.8.2

RUN mkdir -p /src/bison && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/bison/bison-${VERSION}.tar.xz" 2>/tmp/bison-wget.err | \
    tar -xJf - -C /src/bison --strip-components=1 || { cat /tmp/bison-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
