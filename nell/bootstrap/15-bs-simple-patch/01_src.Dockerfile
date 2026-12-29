ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=15-bs-simple-patch
ARG VERSION=1.0

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /tmp/lb && \
    wget --tries=3 -nv -O- "https://codeload.github.com/fosslinux/live-bootstrap/tar.gz/390b0f2633f1fbcf0da8120fae580df6ab81e178" 2>/tmp/live-bootstrap-wget.err | \
    tar -xzf - -C /tmp/lb --strip-components=1 || { cat /tmp/live-bootstrap-wget.err >&2; exit 1; }
RUN mkdir /src/steps && cp -r \
    /tmp/lb/steps/simple-patch-1.0 \
    /tmp/lb/steps/mes-0.28 \
    /tmp/lb/steps/tcc-0.9.26 \
    /tmp/lb/steps/tcc-0.9.27 \
    /tmp/lb/steps/make-3.82 \
    /tmp/lb/steps/patch-2.5.9 \
    /tmp/lb/steps/sed-4.0.9 \
    /tmp/lb/steps/coreutils-5.0 \
    /tmp/lb/steps/bash-2.05b \
    /tmp/lb/steps/grep-2.4 \
    /tmp/lb/steps/gawk-3.0.4 \
    /tmp/lb/steps/m4-1.4.7 \
    /tmp/lb/steps/diffutils-2.7 \
    /tmp/lb/steps/musl-1.1.24 \
    /tmp/lb/steps/gcc-4.7.4 /src/steps/
RUN rm -f /src/steps/*/sources /src/steps/*/*.checksums

FROM scratch
COPY --from=fetch /src/ /src/
