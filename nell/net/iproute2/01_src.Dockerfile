ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=iproute2

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=7.2.0

RUN mkdir -p /src/iproute2 /src/target && \
    wget --tries=3 -nv -O- "https://www.kernel.org/pub/linux/utils/net/iproute2/iproute2-${VERSION}.tar.xz" 2>/tmp/iproute2-wget.err | \
    tar -xJf - -C /src/iproute2 --strip-components=1 || { cat /tmp/iproute2-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
