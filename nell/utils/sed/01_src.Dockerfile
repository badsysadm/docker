ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=sed

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.9

RUN mkdir -p /src/sed /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/sed/sed-${VERSION}.tar.xz" 2>/tmp/sed-wget.err | \
    tar -xJf - -C /src/sed --strip-components=1 || { cat /tmp/sed-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
