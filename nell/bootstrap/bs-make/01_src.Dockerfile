ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-make
ARG VERSION=4.4.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/make/make-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
