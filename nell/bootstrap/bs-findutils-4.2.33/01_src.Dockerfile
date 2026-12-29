ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-findutils-4.2.33
ARG VERSION=4.2.33

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/findutils/findutils-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "813cd9405aceec5cfecbe96400d01e90ddad7b512d3034487176ce5258ab0f78  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
