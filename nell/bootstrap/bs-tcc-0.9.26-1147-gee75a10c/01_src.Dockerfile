ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-0.9.26-1147-gee75a10c
ARG VERSION=0.9.26

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/tcc-0.9.26/ /src/steps/tcc-0.9.26/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/tcc-0.9.26.tar.gz "https://lilypond.org/janneke/tcc/tcc-${VERSION}-1147-gee75a10c.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "6b8cbd0a5fed0636d4f0f763a603247bc1935e206e1cc5bda6a2818bab6e819f  /src/external/distfiles/tcc-0.9.26.tar.gz" | sha256sum -c -
RUN sed -n '1,/^catm .*TCC_PKG}\/config.h$/p' /src/steps/tcc-0.9.26/pass1.kaem > /src/unpack.kaem
RUN sed -n '1,/^# Check tarball/p' /src/steps/tcc-0.9.26/pass1.kaem > /src/vars.kaem
RUN sed -n '/^tcc.* -version$/d; /^cd ${TCC_PKG}$/,/^# Checksums/p' /src/steps/tcc-0.9.26/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
