ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mpfr-4.1.0
ARG VERSION=4.1.0

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirrors.kernel.org/gnu/mpfr/mpfr-${VERSION}.tar.xz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "0c98a3f1732ff6ca4ea690552079da9c597872d30e96ec28414ee23c95558a7f  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg

FROM scratch
COPY --from=fetch /src/ /src/
