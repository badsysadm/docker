ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=jq

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.8.2

RUN mkdir -p /src/jq && \
    wget --tries=3 -nv -O- "https://github.com/jqlang/jq/releases/download/jq-${VERSION}/jq-${VERSION}.tar.gz" 2>/tmp/jq-wget.err | \
    tar -xzf - -C /src/jq --strip-components=1 || { cat /tmp/jq-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
