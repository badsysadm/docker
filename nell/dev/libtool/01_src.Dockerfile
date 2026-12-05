ARG NAME=libtool

FROM oci.badsysadm.local:80/get/source:latest AS build
ARG VERSION=2.6.2

RUN mkdir -p /src/libtool && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/libtool/libtool-${VERSION}.tar.xz" 2>/tmp/libtool-wget.err | \
    tar -xJf - -C /src/libtool --strip-components=1 || { cat /tmp/libtool-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
