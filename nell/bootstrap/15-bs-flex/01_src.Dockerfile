ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=15-bs-flex
ARG VERSION=2.6.4

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://github.com/westes/flex/releases/download/v${VERSION}/flex-${VERSION}.tar.gz" 2>/tmp/flex-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/flex-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
