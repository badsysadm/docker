ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-checksum
ARG VERSION=1.0

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://codeload.github.com/fosslinux/live-bootstrap/tar.gz/390b0f2633f1fbcf0da8120fae580df6ab81e178" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "3ebda2e0c464c106b029be1b03f16dbf5ab21aba56cf7550af70f883e9cb23fd  /tmp/source" | sha256sum -c -
RUN mkdir -p /tmp/lb && tar -xf /tmp/source --strip-components=1 -C /tmp/lb
RUN mkdir /src/steps && cp -r \
    /tmp/lb/steps/checksum-transcriber-1.0 \
    /tmp/lb/steps/simple-patch-1.0 \
    /tmp/lb/steps/mes-0.28 \
    /tmp/lb/steps/tcc-0.9.26 \
    /tmp/lb/steps/tcc-0.9.27 \
    /tmp/lb/steps/make-3.82 \
    /tmp/lb/steps/patch-2.5.9 \
    /tmp/lb/steps/gzip-1.2.4 \
    /tmp/lb/steps/tar-1.12 \
    /tmp/lb/steps/sed-4.0.9 \
    /tmp/lb/steps/bzip2-1.0.8 \
    /tmp/lb/steps/coreutils-5.0 \
    /tmp/lb/steps/oyacc-6.6 \
    /tmp/lb/steps/bash-2.05b \
    /tmp/lb/steps/grep-2.4 \
    /tmp/lb/steps/gawk-3.0.4 \
    /tmp/lb/steps/m4-1.4.7 \
    /tmp/lb/steps/diffutils-2.7 \
    /tmp/lb/steps/musl-1.1.24 \
    /tmp/lb/steps/gcc-4.7.4 /src/steps/
RUN sed -n '1,/^# Checksums/p' /src/steps/checksum-transcriber-1.0/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
