ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=gawk

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=5.4.1

RUN mkdir -p /src/gawk /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/gawk/gawk-${VERSION}.tar.xz" 2>/tmp/gawk-wget.err | \
    tar -xJf - -C /src/gawk --strip-components=1 || { cat /tmp/gawk-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
