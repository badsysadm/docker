ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=polkit

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=127

RUN mkdir -p /src/polkit && \
    wget --tries=3 -nv -O- "https://github.com/polkit-org/polkit/archive/refs/tags/${VERSION}.tar.gz" 2>/tmp/polkit-wget.err | \
    tar -xzf - -C /src/polkit --strip-components=1 || { cat /tmp/polkit-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
