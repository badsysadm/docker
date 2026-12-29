ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/patch-2.5.9/ /src/steps/patch-2.5.9/
RUN mkdir -p /src/steps/patch-2.5.9/build/patch-2.5.9 && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/patch/patch-${VERSION}.tar.gz" 2>/tmp/patch-wget.err | \
    tar -xzf - -C /src/steps/patch-2.5.9/build/patch-2.5.9 --strip-components=1 || { cat /tmp/patch-wget.err >&2; exit 1; }
RUN sed -n '/^set -ex/p; /^cd build/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/patch-2.5.9/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
