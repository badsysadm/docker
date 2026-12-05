ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=grep

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.12

RUN mkdir -p /src/grep && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/grep/grep-${VERSION}.tar.xz" 2>/tmp/grep-wget.err | \
    tar -xJf - -C /src/grep --strip-components=1 || { cat /tmp/grep-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
