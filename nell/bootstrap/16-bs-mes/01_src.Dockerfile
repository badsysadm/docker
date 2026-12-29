ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=16-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/mes-0.28/ /src/steps/mes-0.28/
RUN mkdir -p /src/steps/mes-0.28/build/mes-0.28 && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/mes/mes-${VERSION}.tar.gz" 2>/tmp/mes-wget.err | \
    tar -xzf - -C /src/steps/mes-0.28/build/mes-0.28 --strip-components=1 || { cat /tmp/mes-wget.err >&2; exit 1; }
RUN mkdir -p /src/steps/mes-0.28/build/nyacc-1.00.2 && \
    wget --tries=3 -nv -O- "https://github.com/Googulator/nyacc/releases/download/V1.00.2-lb1/nyacc-1.00.2-lb1.tar.gz" 2>/tmp/nyacc-wget.err | \
    tar -xzf - -C /src/steps/mes-0.28/build/nyacc-1.00.2 --strip-components=1 || { cat /tmp/nyacc-wget.err >&2; exit 1; }
RUN sed -n '1,/^# Check tarball/{ /^# Check tarball/!p; }; /^cd build$/p; /^mes_run=/,/^# Rebuild pregenerated files/{ /^rm .*\.tar/d; p; }' /src/steps/mes-0.28/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
