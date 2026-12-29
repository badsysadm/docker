ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=09-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/05-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tcc-0.9.27/patches/ /src/recipe/patches/
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirror.marwan.ma/savannah/tinycc/tcc-${VERSION}.tar.bz2" 2>/tmp/tcc-wget.err | \
    tar -xjf - -C /src/pkg --strip-components=1 || { cat /tmp/tcc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
