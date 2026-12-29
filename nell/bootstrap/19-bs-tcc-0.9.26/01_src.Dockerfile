ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-tcc-0.9.26
ARG VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/src/bootstrap/16-bs-mes:0.28 AS mes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tcc-0.9.26/ /src/steps/tcc-0.9.26/
RUN mkdir -p /src/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c && \
    wget --tries=3 -nv -O- "https://lilypond.org/janneke/tcc/tcc-${VERSION}-1147-gee75a10c.tar.gz" 2>/tmp/tcc-wget.err | \
    tar -xzf - -C /src/steps/tcc-0.9.26/build/tcc-0.9.26-1147-gee75a10c --strip-components=1 || { cat /tmp/tcc-wget.err >&2; exit 1; }
COPY --from=mes /src/steps/mes-0.28/build/mes-0.28/ /src/steps/tcc-0.9.26/build/mes-0.28/
RUN sed -n '/^set -ex/p; /^MES_ARENA=/,/^TCC_PKG=/p; /^cd build$/p; /^simple-patch /,+1p; /^catm .*config.h$/p' /src/steps/tcc-0.9.26/pass1.kaem > /src/unpack.kaem
RUN sed -n '1,/^TCC_PKG=/p' /src/steps/tcc-0.9.26/pass1.kaem > /src/vars.kaem
RUN sed -n '/^tcc.* -version$/d; /^cd ${TCC_PKG}$/,/^# Checksums/p' /src/steps/tcc-0.9.26/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
