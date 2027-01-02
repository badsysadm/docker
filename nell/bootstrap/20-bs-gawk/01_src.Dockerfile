ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-gawk
ARG VERSION=5.4.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/gawk/gawk-${VERSION}.tar.xz" 2>/tmp/gawk-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/gawk-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
