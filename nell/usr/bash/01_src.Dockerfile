ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bash

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=5.3

RUN mkdir -p /src/bash && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/bash/bash-${VERSION}.tar.gz" 2>/tmp/bash-wget.err | \
    tar -xzf - -C /src/bash --strip-components=1 || { cat /tmp/bash-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
