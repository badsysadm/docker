ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-sed-4.0.9
ARG VERSION=4.0.9

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/sed-4.0.9/ /src/steps/sed-4.0.9/
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/sed/sed-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "c365874794187f8444e5d22998cd5888ffa47f36def4b77517a808dec27c0600  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/steps/sed-4.0.9/build && tar -xf /tmp/source -C /src/steps/sed-4.0.9/build
RUN sed -n '/^set -ex/p; /^cd build$/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/sed-4.0.9/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
