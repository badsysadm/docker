ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=25-bs-bash
ARG VERSION=2.05b

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/bash-2.05b/ /src/steps/bash-2.05b/
RUN mkdir -p /src/steps/bash-2.05b/build/bash-2.05b && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/bash/bash-${VERSION}.tar.gz" 2>/tmp/bash-wget.err | \
    tar -xzf - -C /src/steps/bash-2.05b/build/bash-2.05b --strip-components=1 || { cat /tmp/bash-wget.err >&2; exit 1; }
RUN sed -n '/^install bash .*bin\/$/d; /^set -ex/p; /^cd build$/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/bash-2.05b/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
