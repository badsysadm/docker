ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=cracklib

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.10.3

RUN mkdir -p /src/cracklib /src/target && \
    wget --tries=3 -nv -O- "https://github.com/cracklib/cracklib/releases/download/v${VERSION}/cracklib-${VERSION}.tar.xz" 2>/tmp/cracklib-wget.err | \
    tar -xJf - -C /src/cracklib --strip-components=1 || { cat /tmp/cracklib-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
