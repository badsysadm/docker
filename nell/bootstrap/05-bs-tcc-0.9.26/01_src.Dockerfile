ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=05-bs-tcc-0.9.26
ARG VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/02-bs-mes:0.28 AS mes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /tmp/lb && \
    wget --tries=3 -nv -O- "https://codeload.github.com/fosslinux/live-bootstrap/tar.gz/390b0f2633f1fbcf0da8120fae580df6ab81e178" 2>/tmp/live-bootstrap-wget.err | \
    tar -xzf - -C /tmp/lb --strip-components=1 || { cat /tmp/live-bootstrap-wget.err >&2; exit 1; }

COPY --from=mes /src/steps/mes-0.28/build/mes-0.28/ /src/steps/tcc-0.9.26/build/mes-0.28/
RUN mkdir -p /src/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c && \
    wget --tries=3 -nv -O- "https://lilypond.org/janneke/tcc/tcc-${VERSION}-1147-gee75a10c.tar.gz" 2>/tmp/tcc-wget.err | \
    tar -xzf - -C /src/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c --strip-components=1 || { cat /tmp/tcc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/steps/ /src/steps/
COPY --from=fetch /tmp/lb/steps/tcc-0.9.26/simple-patches/ /src/steps/tcc-0.9.26/patches/
COPY --from=fetch /tmp/lb/steps/tcc-0.9.27/patches/ /src/recipe/tcc-0.9.27/
COPY --from=fetch /tmp/lb/steps/gcc-4.7.4/patches/ /src/recipe/gcc-4.7.4/
