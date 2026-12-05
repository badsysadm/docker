ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ncurses

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=6.6

RUN mkdir -p /src/ncurses && \
    wget --tries=3 -nv -O- "https://invisible-island.net/archives/ncurses/ncurses-${VERSION}.tar.gz" 2>/tmp/ncurses-wget.err | \
    tar -xzf - -C /src/ncurses --strip-components=1 || { cat /tmp/ncurses-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
