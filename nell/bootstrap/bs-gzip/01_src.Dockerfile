ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gzip
ARG VERSION=1.2.4

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/gzip-1.2.4/ /src/steps/gzip-1.2.4/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/gzip-1.2.4.tar.gz "https://mirrors.kernel.org/gnu/gzip/gzip-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "1ca41818a23c9c59ef1d5e1d00c0d5eaa2285d931c0fb059637d7c0cc02ad967  /src/external/distfiles/gzip-1.2.4.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/gzip-1.2.4/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
