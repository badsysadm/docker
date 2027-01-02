ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=22-bs-python
ARG VERSION=3.11.17

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/pkg && \
    wget --tries=3 -nv -O- "https://www.python.org/ftp/python/${VERSION}/Python-${VERSION}.tar.xz" 2>/tmp/python-wget.err | \
    tar -xJf - -C /src/pkg --strip-components=1 || { cat /tmp/python-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
