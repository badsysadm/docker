ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tcc-0.9.27/ /src/steps/tcc-0.9.27/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/tcc-0.9.27.tar.bz2 "https://mirror.marwan.ma/savannah/tinycc/tcc-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "de23af78fca90ce32dff2dd45b3432b2334740bb9bb7b05bf60fdbfc396ceb9c  /src/external/distfiles/tcc-0.9.27.tar.bz2" | sha256sum -c -
RUN sed -n '/^simple-patch .*tccelf.c/,+1d; 1,/^# Test/p' /src/steps/tcc-0.9.27/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
