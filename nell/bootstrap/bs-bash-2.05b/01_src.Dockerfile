ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bash-2.05b
ARG VERSION=2.05b

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/bash-2.05b/ /src/steps/bash-2.05b/
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/bash/bash-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "ba03d412998cc54bd0b0f2d6c32100967d3137098affdc2d32e6e7c11b163fe4  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/steps/bash-2.05b/build && tar -xf /tmp/source -C /src/steps/bash-2.05b/build
RUN sed -n '/^install bash .*bin\/$/d; /^set -ex/p; /^cd build$/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/bash-2.05b/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
