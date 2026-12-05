ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=pciutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.15.0

RUN mkdir -p /src/pciutils && \
    wget --tries=3 -nv -O- "https://mirrors.edge.kernel.org/pub/software/utils/pciutils/pciutils-${VERSION}.tar.xz" 2>/tmp/pciutils-wget.err | \
    tar -xJf - -C /src/pciutils --strip-components=1 || { cat /tmp/pciutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
