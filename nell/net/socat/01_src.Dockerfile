ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=socat

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.8.1.3

RUN mkdir -p /src/socat && \
    wget --tries=3 -nv -O- "http://www.dest-unreach.org/socat/download/socat-${VERSION}.tar.gz" 2>/tmp/socat-wget.err | \
    tar -xzf - -C /src/socat --strip-components=1 || { cat /tmp/socat-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
