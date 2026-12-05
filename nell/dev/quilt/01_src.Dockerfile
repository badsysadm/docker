ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=quilt

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=0.69

RUN mkdir -p /src/quilt && \
    wget --tries=3 -nv -O- "https://deb.debian.org/debian/pool/main/q/quilt/quilt_${VERSION}.orig.tar.gz" 2>/tmp/quilt-wget.err | \
    tar -xzf - -C /src/quilt --strip-components=1 || { cat /tmp/quilt-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
