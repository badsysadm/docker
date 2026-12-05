ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=console-setup

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.249

RUN mkdir -p /src/console-setup && \
    wget --tries=3 -nv -O- "https://deb.debian.org/debian/pool/main/c/console-setup/console-setup_${VERSION}.tar.xz" 2>/tmp/console-setup-wget.err | \
    tar -xJf - -C /src/console-setup --strip-components=1 || { cat /tmp/console-setup-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
