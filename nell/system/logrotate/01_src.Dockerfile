ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=logrotate

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.22.0

RUN mkdir -p /src/logrotate /src/target && \
    wget --tries=3 -nv -O- "https://github.com/logrotate/logrotate/releases/download/${VERSION}/logrotate-${VERSION}.tar.xz" 2>/tmp/logrotate-wget.err | \
    tar -xJf - -C /src/logrotate --strip-components=1 || { cat /tmp/logrotate-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
