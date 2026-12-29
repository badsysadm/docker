ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=36-bs-gmp
ARG VERSION=6.2.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/gmp/gmp-${VERSION}.tar.xz" 2>/tmp/gmp-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/gmp-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
