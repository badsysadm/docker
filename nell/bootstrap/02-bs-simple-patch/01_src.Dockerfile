ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=02-bs-simple-patch
ARG VERSION=1.0

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /tmp/lb && \
    wget --tries=3 -nv -O- "https://codeload.github.com/fosslinux/live-bootstrap/tar.gz/390b0f2633f1fbcf0da8120fae580df6ab81e178" 2>/tmp/live-bootstrap-wget.err | \
    tar -xzf - -C /tmp/lb --strip-components=1 || { cat /tmp/live-bootstrap-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /tmp/lb/steps/simple-patch-1.0/src/ /src/steps/simple-patch-1.0/src/
COPY --from=fetch /tmp/lb/steps/mes-0.28/files/ /src/steps/mes-0.28/files/
COPY --from=fetch /tmp/lb/steps/tcc-0.9.26/simple-patches/ /src/steps/tcc-0.9.26/simple-patches/
COPY --from=fetch /tmp/lb/steps/tcc-0.9.27/patches/ /src/steps/tcc-0.9.27/patches/
COPY --from=fetch /tmp/lb/steps/m4-1.4.7/mk/ /src/steps/m4-1.4.7/mk/
COPY --from=fetch /tmp/lb/steps/musl-1.1.24/patches/madvise_preserve_errno.patch /src/steps/musl-1.1.24/patches/madvise_preserve_errno.patch
COPY --from=fetch /tmp/lb/steps/gcc-4.7.4/patches/ /src/steps/gcc-4.7.4/patches/
