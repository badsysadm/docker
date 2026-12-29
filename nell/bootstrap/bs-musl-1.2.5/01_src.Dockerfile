ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl-1.2.5
ARG VERSION=1.2.5

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://musl.libc.org/releases/musl-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "a9a118bbe84d8764da0ea0d28b3ab3fae8477fc7e4085d90102b8596fc7c75e4  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
