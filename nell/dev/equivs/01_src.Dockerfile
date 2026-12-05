ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=equivs

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.3.3

RUN mkdir -p /src/equivs && \
    wget --tries=3 -nv -O- "https://deb.debian.org/debian/pool/main/e/equivs/equivs_${VERSION}.tar.xz" 2>/tmp/equivs-wget.err | \
    tar -xJf - -C /src/equivs --strip-components=1 || { cat /tmp/equivs-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
