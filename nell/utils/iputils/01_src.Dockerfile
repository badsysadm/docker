ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=iputils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=20250605

RUN mkdir -p /src/iputils /src/target && \
    wget --tries=3 -nv -O- "https://github.com/iputils/iputils/archive/refs/tags/${VERSION}.tar.gz" 2>/tmp/iputils-wget.err | \
    tar -xzf - -C /src/iputils --strip-components=1 || { cat /tmp/iputils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
