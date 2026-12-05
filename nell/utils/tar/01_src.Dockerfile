ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=tar

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.35

RUN mkdir -p /src/tar /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/tar/tar-${VERSION}.tar.gz" 2>/tmp/tar-wget.err | \
    tar -xzf - -C /src/tar --strip-components=1 || { cat /tmp/tar-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
