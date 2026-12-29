ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=13-bs-m4
ARG VERSION=1.4.7

FROM ${REGISTRY}/src/bootstrap/02-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/m4/m4-${VERSION}.tar.bz2" 2>/tmp/m4-wget.err | \
    tar -xjf - -C /src/pkg --strip-components=1 || { cat /tmp/m4-wget.err >&2; exit 1; }
COPY --from=recipes /src/steps/m4-1.4.7/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
