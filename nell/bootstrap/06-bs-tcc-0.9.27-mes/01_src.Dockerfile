ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=06-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27
ARG TCC_VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/05-bs-tcc-${TCC_VERSION}:${TCC_VERSION} AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/recipe/tcc/ /src/recipe/patches/
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirror.marwan.ma/savannah/tinycc/tcc-${VERSION}.tar.bz2" 2>/tmp/tcc-wget.err | \
    tar -xjf - -C /src/pkg --strip-components=1 || { cat /tmp/tcc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
