ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=39-bs-gcc-15.2.0
ARG VERSION=15.2.0

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/gcc/gcc-${VERSION}/gcc-${VERSION}.tar.xz" 2>/tmp/gcc-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/gcc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
