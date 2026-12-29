ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=10-bs-musl-1.2.5-tcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://musl.libc.org/releases/musl-${VERSION}.tar.gz" 2>/tmp/musl-wget.err | \
    tar -xzf - -C /src/pkg --strip-components=1 || { cat /tmp/musl-wget.err >&2; exit 1; }

RUN printf '#define VERSION "%s"\n' "${VERSION}" > /src/version.h

FROM scratch
COPY --from=fetch /src/ /src/
