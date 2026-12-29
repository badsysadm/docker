ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-diffutils-2.7
ARG VERSION=2.7

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/diffutils/diffutils-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "d5f2489c4056a31528e3ada4adacc23d498532b0af1a980f2f76158162b139d6  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg
COPY --from=recipes /src/steps/diffutils-2.7/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
