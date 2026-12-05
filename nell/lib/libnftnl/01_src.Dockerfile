ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libnftnl

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.3.2

RUN mkdir -p /src/libnftnl && \
    wget --tries=3 -nv -O- "https://www.netfilter.org/pub/libnftnl/libnftnl-${VERSION}.tar.xz" 2>/tmp/libnftnl-wget.err | \
    tar -xJf - -C /src/libnftnl --strip-components=1 || { cat /tmp/libnftnl-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
