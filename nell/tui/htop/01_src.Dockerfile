ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=htop

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.5.3

RUN mkdir -p /src/htop && \
    wget --tries=3 -nv -O- "https://github.com/htop-dev/htop/releases/download/${VERSION}/htop-${VERSION}.tar.xz" 2>/tmp/htop-wget.err | \
    tar -xJf - -C /src/htop --strip-components=1 || { cat /tmp/htop-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
