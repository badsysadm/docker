ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-tcc-0.9.27-mes
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/src/bootstrap/16-bs-mes:0.28 AS mes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tcc-0.9.27/ /src/steps/tcc-0.9.27/
RUN mkdir -p /src/steps/tcc-0.9.27/build/tcc-0.9.27 && \
    wget --tries=3 -nv -O- "https://mirror.marwan.ma/savannah/tinycc/tcc-${VERSION}.tar.bz2" 2>/tmp/tcc-wget.err | \
    tar -xjf - -C /src/steps/tcc-0.9.27/build/tcc-0.9.27 --strip-components=1 || { cat /tmp/tcc-wget.err >&2; exit 1; }
COPY --from=mes /src/steps/mes-0.28/build/mes-0.28/ /src/steps/tcc-0.9.27/build/mes-0.28/
RUN sed -n '/^set -ex/p; /^cd build$/p; /^simple-patch .*tcctools.c/,+1p; /^cd [$]{pkg}$/,/^# Test/p' /src/steps/tcc-0.9.27/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
