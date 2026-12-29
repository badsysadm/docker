ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-bash-seed
ARG VERSION=2.05b

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/bash-2.05b/ /src/steps/bash-2.05b/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/bash-2.05b.tar.gz "https://mirrors.kernel.org/gnu/bash/bash-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "ba03d412998cc54bd0b0f2d6c32100967d3137098affdc2d32e6e7c11b163fe4  /src/external/distfiles/bash-2.05b.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/bash-2.05b/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
