ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=git

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.56.0

RUN mkdir -p /src/git && \
    wget --tries=3 -nv -O- "https://www.kernel.org/pub/software/scm/git/git-${VERSION}.tar.xz" 2>/tmp/git-wget.err | \
    tar -xJf - -C /src/git --strip-components=1 || { cat /tmp/git-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
