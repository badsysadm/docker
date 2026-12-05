ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=aide

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=0.19.4

RUN mkdir -p /src/aide /src/target && \
    wget --tries=3 -nv -O- "https://github.com/aide/aide/releases/download/v${VERSION}/aide-${VERSION}.tar.gz" 2>/tmp/aide-wget.err | \
    tar -xzf - -C /src/aide --strip-components=1 || { cat /tmp/aide-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
