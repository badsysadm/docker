ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=autoconf

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.73

RUN mkdir -p /src/autoconf && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/autoconf/autoconf-${VERSION}.tar.xz" 2>/tmp/autoconf-wget.err | \
    tar -xJf - -C /src/autoconf --strip-components=1 || { cat /tmp/autoconf-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
