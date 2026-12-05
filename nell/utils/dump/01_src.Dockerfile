ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=dump

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=0.4b56

RUN mkdir -p /src/dump /src/target && \
    wget --tries=3 -nv -O- "https://downloads.sourceforge.net/project/dump/dump/${VERSION}/dump-${VERSION}.tar.gz" 2>/tmp/dump-wget.err | \
    tar -xzf - -C /src/dump --strip-components=1 || { cat /tmp/dump-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
