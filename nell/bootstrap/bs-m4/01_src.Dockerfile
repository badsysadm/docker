ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-m4
ARG VERSION=1.4.19

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/m4/m4-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "63aede5c6d33b6d9b13511cd0be2cac046f2e70fd0a07aa9573a04a82783af96  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
