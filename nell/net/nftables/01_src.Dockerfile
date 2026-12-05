ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=nftables

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.1.7

RUN mkdir -p /src/nftables && \
    wget --tries=3 -nv -O- "https://www.netfilter.org/pub/nftables/nftables-${VERSION}.tar.xz" 2>/tmp/nftables-wget.err | \
    tar -xJf - -C /src/nftables --strip-components=1 || { cat /tmp/nftables-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
