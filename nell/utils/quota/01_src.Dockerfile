ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=quota

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.11

RUN mkdir -p /src/quota && \
    wget --tries=3 -nv -O- "https://downloads.sourceforge.net/project/linuxquota/quota-tools/${VERSION}/quota-${VERSION}.tar.gz" 2>/tmp/quota-wget.err | \
    tar -xzf - -C /src/quota --strip-components=1 || { cat /tmp/quota-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
