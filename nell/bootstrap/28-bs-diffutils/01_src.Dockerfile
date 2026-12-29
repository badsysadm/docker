ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=28-bs-diffutils
ARG VERSION=2.7

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/diffutils/diffutils-${VERSION}.tar.gz" 2>/tmp/diffutils-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/diffutils-wget.err >&2; exit 1; }
COPY --from=recipes /src/steps/diffutils-2.7/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
