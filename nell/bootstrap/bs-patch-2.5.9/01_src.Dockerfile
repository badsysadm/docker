ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-patch-2.5.9
ARG VERSION=2.5.9

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/patch-2.5.9/ /src/steps/patch-2.5.9/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/patch-2.5.9.tar.gz "https://mirrors.kernel.org/gnu/patch/patch-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "ecb5c6469d732bcf01d6ec1afe9e64f1668caba5bfdb103c28d7f537ba3cdb8a  /src/external/distfiles/patch-2.5.9.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/patch-2.5.9/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
