ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=14-bs-gcc-4.7.4
ARG VERSION=4.7.4

FROM ${REGISTRY}/src/bootstrap/05-bs-tcc-0.9.26:0.9.26 AS recipes
FROM ${REGISTRY}/src/bootstrap/10-bs-binutils:2.30 AS binutils_source
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/gcc/gcc-${VERSION}/gcc-${VERSION}.tar.bz2" 2>/tmp/gcc-wget.err | \
    tar -xjf - -C /src/pkg --strip-components=1 || { cat /tmp/gcc-wget.err >&2; exit 1; }
COPY --from=recipes /src/recipe/gcc-4.7.4/ /src/recipe/patches/
COPY --from=binutils_source /src/pkg/config.sub /src/config.sub

FROM scratch
COPY --from=fetch /src/ /src/
