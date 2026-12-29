ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=24-bs-coreutils
ARG VERSION=5.0

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/coreutils-5.0/ /src/steps/coreutils-5.0/
RUN mkdir -p /src/steps/coreutils-5.0/build/coreutils-5.0 && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/coreutils/coreutils-${VERSION}.tar.bz2" 2>/tmp/coreutils-wget.err | \
    tar -xjf - -C /src/steps/coreutils-5.0/build/coreutils-5.0 --strip-components=1 || { cat /tmp/coreutils-wget.err >&2; exit 1; }
RUN sed -n '/^set -ex/p; /^cd build$/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/coreutils-5.0/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
