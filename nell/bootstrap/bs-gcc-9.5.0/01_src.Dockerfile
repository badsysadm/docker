ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-9.5.0
ARG VERSION=9.5.0

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/gcc/gcc-${VERSION}/gcc-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "27769f64ef1d4cd5e2be8682c0c93f9887983e6cfd1a927ce5a0a2915a95cf8f  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
