ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=25-bs-grep
ARG VERSION=2.4

FROM ${REGISTRY}/src/bootstrap/14-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/grep/grep-${VERSION}.tar.gz" 2>/tmp/grep-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/grep-wget.err >&2; exit 1; }
COPY --from=recipes /src/steps/grep-2.4/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
