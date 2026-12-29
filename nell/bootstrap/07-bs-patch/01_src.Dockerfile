ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=07-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/patch/patch-${VERSION}.tar.gz" 2>/tmp/patch-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/patch-wget.err >&2; exit 1; }
RUN printf '#define PACKAGE_VERSION "%s"\n' "${VERSION}" > /src/config.h

FROM scratch
COPY --from=fetch /src/ /src/
