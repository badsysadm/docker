ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ca-certificates

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2026-11-05

RUN mkdir -p /src/ca-certificates && \
    wget --tries=3 -nv \
        "https://curl.se/ca/cacert-${VERSION}.pem" \
        -O /src/ca-certificates/cacert.pem 2>/tmp/ca-certificates-wget.err || \
    { cat /tmp/ca-certificates-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
