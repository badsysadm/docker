ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-binutils-seed
ARG VERSION=2.30

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/binutils/binutils-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "6e46b8aeae2f727a36f0bd9505e405768a72218f1796f0d09757d45209871ae6  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
