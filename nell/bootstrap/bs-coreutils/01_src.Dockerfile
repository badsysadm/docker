ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-coreutils
ARG VERSION=9.4

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/coreutils/coreutils-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "ea613a4cf44612326e917201bbbcdfbd301de21ffc3b59b6e5c07e040b275e52  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
