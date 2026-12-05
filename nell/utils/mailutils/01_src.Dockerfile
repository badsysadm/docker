ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=mailutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.21

RUN mkdir -p /src/mailutils && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/mailutils/mailutils-${VERSION}.tar.xz" 2>/tmp/mailutils-wget.err | \
    tar -xJf - -C /src/mailutils --strip-components=1 || { cat /tmp/mailutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
