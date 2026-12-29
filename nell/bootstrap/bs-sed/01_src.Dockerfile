ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-sed
ARG VERSION=4.8

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/sed/sed-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "f79b0cfea71b37a8eeec8490db6c5f7ae7719c35587f21edb0617f370eeff633  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
