ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=acl

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.4.0

RUN mkdir -p /src/acl && \
    wget --tries=3 -nv -O- "https://download.savannah.nongnu.org/releases/acl/acl-${VERSION}.tar.xz" 2>/tmp/acl-wget.err | \
    tar -xJf - -C /src/acl --strip-components=1 || { cat /tmp/acl-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
