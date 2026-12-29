ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bison
ARG VERSION=3.8.2

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/bison/bison-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "9bba0214ccf7f1079c5d59210045227bcf619519840ebfa80cd3849cff5a5bf2  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
