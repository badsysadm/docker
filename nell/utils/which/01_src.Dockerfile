ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=which

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.25

RUN mkdir -p /src/which && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/which/which-${VERSION}.tar.gz" 2>/tmp/which-wget.err | \
    tar -xzf - -C /src/which --strip-components=1 || { cat /tmp/which-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
