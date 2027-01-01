ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-bison
ARG VERSION=3.8.2

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/bison/bison-${VERSION}.tar.xz" 2>/tmp/bison-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/bison-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
