ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=zlib

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.3.1

RUN mkdir -p /src/zlib && \
    wget --tries=3 -nv -O- "https://zlib.net/fossils/zlib-${VERSION}.tar.gz" 2>/tmp/zlib-wget.err | \
    tar -xzf - -C /src/zlib --strip-components=1 || { cat /tmp/zlib-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
