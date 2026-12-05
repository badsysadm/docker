ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=sudo

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.9.17p2

RUN mkdir -p /src/sudo /src/target && \
    wget --tries=3 -nv -O- "https://github.com/sudo-project/sudo/archive/refs/tags/v${VERSION}.tar.gz" 2>/tmp/sudo-wget.err | \
    tar -xzf - -C /src/sudo --strip-components=1 || { cat /tmp/sudo-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
