ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-busybox
ARG VERSION=1.36.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://busybox.net/downloads/busybox-${VERSION}.tar.bz2" 2>/tmp/busybox-wget.err | \
    tar -xjf - -C /src/pkg --strip-components=1 || { cat /tmp/busybox-wget.err >&2; exit 1; }

RUN printf '#define BB_VER "%s"\n' "${VERSION}" > /src/version.h

FROM scratch
COPY --from=fetch /src/ /src/
