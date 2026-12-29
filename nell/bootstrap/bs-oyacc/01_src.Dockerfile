ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-oyacc
ARG VERSION=6.6

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
COPY --from=recipes /src/steps/oyacc-6.6/ /src/steps/oyacc-6.6/
RUN mkdir -p /src/external/distfiles
RUN wget --tries=3 -nv -O /src/external/distfiles/oyacc-6.6.tar.gz "https://github.com/ibara/yacc/releases/download/oyacc-${VERSION}/oyacc-${VERSION}.tar.gz" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "eb0866e740b79bd3a23e0ca47885eb3148aab18d77a4bedba96e979d8b4ebfe1  /src/external/distfiles/oyacc-6.6.tar.gz" | sha256sum -c -
RUN sed -n '1,/^# Checksums/p' /src/steps/oyacc-6.6/pass1.kaem > /src/pass.kaem

FROM scratch
COPY --from=fetch /src/ /src/
