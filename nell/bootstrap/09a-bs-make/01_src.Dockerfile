ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=09a-bs-make
ARG VERSION=4.4.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/make/make-${VERSION}.tar.gz" 2>/tmp/make-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/make-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
