ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tcc-0.9.27/ /src/steps/tcc-0.9.27/
RUN wget --tries=3 -nv -O /tmp/source "https://mirror.marwan.ma/savannah/tinycc/tcc-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "de23af78fca90ce32dff2dd45b3432b2334740bb9bb7b05bf60fdbfc396ceb9c  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/steps/tcc-0.9.27/build && tar -xf /tmp/source -C /src/steps/tcc-0.9.27/build
RUN sed -n '/^set -ex/p; /^cd build$/p; /^ungz /p; /^simple-patch .*tcctools.c/,+1p; /^untar --non-strict/,/^# Test/p' /src/steps/tcc-0.9.27/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
