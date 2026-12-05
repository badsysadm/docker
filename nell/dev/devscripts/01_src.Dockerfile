ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=devscripts

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.26.13

RUN mkdir -p /src/devscripts && \
    wget --tries=3 -nv -O- "https://deb.debian.org/debian/pool/main/d/devscripts/devscripts_${VERSION}.tar.xz" 2>/tmp/devscripts-wget.err | \
    tar -xJf - -C /src/devscripts --strip-components=1 || { cat /tmp/devscripts-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
