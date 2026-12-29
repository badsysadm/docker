ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-grep-2.4
ARG VERSION=2.4

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/grep/grep-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "a32032bab36208509466654df12f507600dfe0313feebbcd218c32a70bf72a16  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg
COPY --from=recipes /src/steps/grep-2.4/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
