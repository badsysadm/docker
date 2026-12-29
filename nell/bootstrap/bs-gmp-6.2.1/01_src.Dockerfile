ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gmp-6.2.1
ARG VERSION=6.2.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/gmp/gmp-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "fd4829912cddd12f84181c3451cc752be224643e87fac497b69edddadc49b4f2  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
