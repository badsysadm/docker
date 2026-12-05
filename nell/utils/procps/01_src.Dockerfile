ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=procps

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.0.7

RUN mkdir -p /src/procps && \
    wget --tries=3 -nv -O- "https://downloads.sourceforge.net/project/procps-ng/Production/procps-ng-${VERSION}.tar.xz" 2>/tmp/procps-wget.err | \
    tar -xJf - -C /src/procps --strip-components=1 || { cat /tmp/procps-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
