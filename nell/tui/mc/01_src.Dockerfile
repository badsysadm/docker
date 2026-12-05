ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=mc

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.8.33

RUN mkdir -p /src/mc && \
    wget --tries=3 -nv -O- "https://ftp.osuosl.org/pub/midnightcommander/mc-${VERSION}.tar.xz" 2>/tmp/mc-wget.err | \
    tar -xJf - -C /src/mc --strip-components=1 || { cat /tmp/mc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
