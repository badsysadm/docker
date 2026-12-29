ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=35-bs-findutils
ARG VERSION=4.2.33

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/findutils/findutils-${VERSION}.tar.gz" 2>/tmp/findutils-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/findutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
