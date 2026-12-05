ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=chrony

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.9

RUN mkdir -p /src/chrony && \
    wget --tries=3 -nv -O- "https://chrony-project.org/releases/chrony-${VERSION}.tar.gz" 2>/tmp/chrony-wget.err | \
    tar -xzf - -C /src/chrony --strip-components=1 || { cat /tmp/chrony-wget.err >&2; exit 1; }

FROM scratch
COPY --from=build /src/ /src/
