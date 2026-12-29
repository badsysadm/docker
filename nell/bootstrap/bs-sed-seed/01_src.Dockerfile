ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-sed-seed
ARG VERSION=4.0.9

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/sed-4.0.9/ /src/steps/sed-4.0.9/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/sed-4.0.9.tar.gz "https://mirrors.kernel.org/gnu/sed/sed-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "c365874794187f8444e5d22998cd5888ffa47f36def4b77517a808dec27c0600  /src/external/distfiles/sed-4.0.9.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/sed-4.0.9/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
