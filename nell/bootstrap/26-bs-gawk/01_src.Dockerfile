ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=26-bs-gawk
ARG VERSION=3.0.4

FROM ${REGISTRY}/src/bootstrap/14-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/gawk/gawk-${VERSION}.tar.gz" 2>/tmp/gawk-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/gawk-wget.err >&2; exit 1; }
COPY --from=recipes /src/steps/gawk-3.0.4/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
