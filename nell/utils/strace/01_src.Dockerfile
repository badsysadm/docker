ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=strace

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=7.2

RUN mkdir -p /src/strace /src/target && \
    wget --tries=3 -nv -O- "https://github.com/strace/strace/releases/download/v${VERSION}/strace-${VERSION}.tar.xz" 2>/tmp/strace-wget.err | \
    tar -xJf - -C /src/strace --strip-components=1 || { cat /tmp/strace-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
