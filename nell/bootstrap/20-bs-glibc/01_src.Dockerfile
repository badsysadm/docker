ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-glibc
ARG VERSION=2.44
ARG LINUX_VERSION=6.16.12

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
ARG LINUX_VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/glibc/glibc-${VERSION}.tar.xz" 2>/tmp/glibc-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/glibc-wget.err >&2; exit 1; }
RUN mkdir -p /src/linux && \
    wget --tries=3 -nv -O- "https://www.kernel.org/pub/linux/kernel/v6.x/linux-${LINUX_VERSION}.tar.xz" 2>/tmp/linux-wget.err | \
    tar -xJf - -C /src/linux --strip-components=1 || { cat /tmp/linux-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
