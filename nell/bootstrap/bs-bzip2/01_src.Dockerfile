ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bzip2
ARG VERSION=1.0.8

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/bzip2-1.0.8/ /src/steps/bzip2-1.0.8/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/bzip2-1.0.8.tar.gz "https://sourceware.org/pub/bzip2/bzip2-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269  /src/external/distfiles/bzip2-1.0.8.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Test/p' /src/steps/bzip2-1.0.8/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
