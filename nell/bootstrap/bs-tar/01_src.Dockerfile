ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tar
ARG VERSION=1.12

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tar-1.12/ /src/steps/tar-1.12/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/tar-1.12.tar.gz "https://mirrors.kernel.org/gnu/tar/tar-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "c6c37e888b136ccefab903c51149f4b7bd659d69d4aea21245f61053a57aa60a  /src/external/distfiles/tar-1.12.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/tar-1.12/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
