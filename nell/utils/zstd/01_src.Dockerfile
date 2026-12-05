ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=zstd

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.6.0

RUN mkdir -p /src/zstd && \
    wget --tries=3 -nv -O- "https://github.com/facebook/zstd/releases/download/v${VERSION}/zstd-${VERSION}.tar.gz" 2>/tmp/zstd-wget.err | \
    tar -xzf - -C /src/zstd --strip-components=1 || { cat /tmp/zstd-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
