ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=21-bs-make
ARG VERSION=3.82

FROM ${REGISTRY}/src/bootstrap/15-bs-simple-patch:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/make-3.82/ /src/steps/make-3.82/
RUN mkdir -p /src/steps/make-3.82/build/make-3.82 && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/make/make-${VERSION}.tar.bz2" 2>/tmp/make-wget.err | \
    tar -xjf - -C /src/steps/make-3.82/build/make-3.82 --strip-components=1 || { cat /tmp/make-wget.err >&2; exit 1; }
RUN sed -n '/^set -ex/p; /^cd build/p; /^cd [$]{pkg}$/,/^# Test/p' /src/steps/make-3.82/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
