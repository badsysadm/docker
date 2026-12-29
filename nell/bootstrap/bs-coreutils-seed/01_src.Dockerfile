ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-coreutils-seed
ARG VERSION=5.0

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/coreutils-5.0/ /src/steps/coreutils-5.0/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/coreutils-5.0.tar.bz2 "https://mirrors.kernel.org/gnu/coreutils/coreutils-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "c25b36b8af6e0ad2a875daf4d6196bd0df28a62be7dd252e5f99a4d5d7288d95  /src/external/distfiles/coreutils-5.0.tar.bz2" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/coreutils-5.0/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
