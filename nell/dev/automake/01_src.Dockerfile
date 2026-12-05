ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=automake

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.19

RUN mkdir -p /src/automake && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/automake/automake-${VERSION}.tar.xz" 2>/tmp/automake-wget.err | \
    tar -xJf - -C /src/automake --strip-components=1 || { cat /tmp/automake-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
