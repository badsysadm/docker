ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mpc-1.2.1
ARG VERSION=1.2.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/mpc/mpc-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "17503d2c395dfcf106b622dc142683c1199431d095367c6aacba6eec30340459  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
