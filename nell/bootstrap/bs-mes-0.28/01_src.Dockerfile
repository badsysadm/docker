ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-mes-0.28
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/mes-0.28/ /src/steps/mes-0.28/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/mes-0.28.tar.gz "https://mirrors.kernel.org/gnu/mes/mes-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "22d92e0b76d413dacd2eaa6db864093926f111389aa515a447555d4a2ff07842  /src/external/distfiles/mes-0.28.tar.gz" | sha256sum -c -
RUN wget --tries=3 -nv -O /src/external/distfiles/nyacc-1.00.2-lb1.tar.gz "https://github.com/Googulator/nyacc/releases/download/V1.00.2-lb1/nyacc-1.00.2-lb1.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "708c943f89c972910e9544ee077771acbd0a2c0fc6d33496fe158264ddb65327  /src/external/distfiles/nyacc-1.00.2-lb1.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Rebuild pregenerated files/p' /src/steps/mes-0.28/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
