ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=make

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.4.1

RUN mkdir -p /src/make && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/make/make-${VERSION}.tar.gz" 2>/tmp/make-wget.err | \
    tar -xzf - -C /src/make --strip-components=1 || { cat /tmp/make-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
