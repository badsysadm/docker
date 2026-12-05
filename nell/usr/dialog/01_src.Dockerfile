ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=dialog

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.3-20260721

RUN mkdir -p /src/dialog && \
    wget --tries=3 -nv -O- "https://invisible-mirror.net/archives/dialog/dialog-${VERSION}.tgz" 2>/tmp/dialog-wget.err | \
    tar -xzf - -C /src/dialog --strip-components=1 || { cat /tmp/dialog-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
