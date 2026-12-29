ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=32-bs-gcc-4.0.4
ARG VERSION=4.0.4

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/gcc/gcc-${VERSION}/gcc-core-${VERSION}.tar.bz2" 2>/tmp/gcc-wget.err | \
    tar -xjf - -C /src/pkg --strip-components=1 || { cat /tmp/gcc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
