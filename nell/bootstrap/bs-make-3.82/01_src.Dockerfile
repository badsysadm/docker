ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-make-3.82
ARG VERSION=3.82

FROM ${REGISTRY}/src/bootstrap/bs-checksum-transcriber-1.0:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/make-3.82/ /src/steps/make-3.82/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/make-3.82.tar.bz2 "https://mirrors.kernel.org/gnu/make/make-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "e2c1a73f179c40c71e2fe8abf8a8a0688b8499538512984da4a76958d0402966  /src/external/distfiles/make-3.82.tar.bz2" | sha256sum -c -
RUN sed -n '1,/^# Test/p' /src/steps/make-3.82/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
