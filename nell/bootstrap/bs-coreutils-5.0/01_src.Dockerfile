ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-coreutils-5.0
ARG VERSION=5.0

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/coreutils-5.0/ /src/steps/coreutils-5.0/
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/coreutils/coreutils-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "c25b36b8af6e0ad2a875daf4d6196bd0df28a62be7dd252e5f99a4d5d7288d95  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/steps/coreutils-5.0/build && tar -xf /tmp/source -C /src/steps/coreutils-5.0/build
RUN sed -n '/^set -ex/p; /^cd build$/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/coreutils-5.0/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
