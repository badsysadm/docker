ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=shadow

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.20.3

RUN mkdir -p /src/shadow && \
    wget --tries=3 -nv -O- "https://github.com/shadow-maint/shadow/releases/download/${VERSION}/shadow-${VERSION}.tar.xz" 2>/tmp/shadow-wget.err | \
    tar -xJf - -C /src/shadow --strip-components=1 || { cat /tmp/shadow-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
