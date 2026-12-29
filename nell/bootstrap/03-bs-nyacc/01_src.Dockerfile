ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-nyacc
ARG VERSION=1.00.2-lb1

FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN mkdir -p /src/steps/mes-0.28/build/nyacc-1.00.2 && \
    wget --tries=3 -nv -O- "https://github.com/Googulator/nyacc/releases/download/V${VERSION}/nyacc-${VERSION}.tar.gz" 2>/tmp/nyacc-wget.err | \
    tar -xzf - -C /src/steps/mes-0.28/build/nyacc-1.00.2 --strip-components=1 || { cat /tmp/nyacc-wget.err >&2; exit 1; }

FROM scratch
COPY --from=fetch /src/ /src/
