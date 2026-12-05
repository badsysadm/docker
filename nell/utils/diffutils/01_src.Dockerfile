ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=diffutils

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.12

RUN mkdir -p /src/diffutils /src/target && \
    wget --tries=3 -nv -O- "https://ftp.gnu.org/gnu/diffutils/diffutils-${VERSION}.tar.xz" 2>/tmp/diffutils-wget.err | \
    tar -xJf - -C /src/diffutils --strip-components=1 || { cat /tmp/diffutils-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
