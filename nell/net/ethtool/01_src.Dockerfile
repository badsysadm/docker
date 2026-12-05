ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ethtool

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=7.2

RUN mkdir -p /src/ethtool && \
    wget --tries=3 -nv -O- "https://www.kernel.org/pub/software/network/ethtool/ethtool-${VERSION}.tar.xz" 2>/tmp/ethtool-wget.err | \
    tar -xJf - -C /src/ethtool --strip-components=1 || { cat /tmp/ethtool-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
