ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=27-bs-mpc
ARG VERSION=1.2.1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://mirrors.kernel.org/gnu/mpc/mpc-${VERSION}.tar.gz" 2>/tmp/mpc-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/mpc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
