ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-4.0.4
ARG VERSION=4.0.4

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/gcc/gcc-${VERSION}/gcc-core-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "e9bf58c761a4f988311aef6b41f12fd5c7e51d09477468fb73826aecc1be32e7  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
