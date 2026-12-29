ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-sed
ARG VERSION=4.0.9

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/sed-4.0.9/ /src/steps/sed-4.0.9/
RUN mkdir -p /src/steps/sed-4.0.9/build/sed-4.0.9 && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/sed/sed-${VERSION}.tar.gz" 2>/tmp/sed-wget.err | \
    tar -xzf - -C /src/steps/sed-4.0.9/build/sed-4.0.9 --strip-components=1 || { cat /tmp/sed-wget.err >&2; exit 1; }
RUN sed -n '/^set -ex/p; /^cd build$/p; /^cd [$]{pkg}$/,/^# Checksums/p' /src/steps/sed-4.0.9/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
