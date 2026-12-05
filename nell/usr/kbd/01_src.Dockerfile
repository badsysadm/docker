ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=kbd

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.10.0

RUN mkdir -p /src/kbd /src/target && \
    wget --tries=3 -nv -O- "https://mirrors.edge.kernel.org/pub/linux/utils/kbd/kbd-${VERSION}.tar.xz" 2>/tmp/kbd-wget.err | \
    tar -xJf - -C /src/kbd --strip-components=1 || { cat /tmp/kbd-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
