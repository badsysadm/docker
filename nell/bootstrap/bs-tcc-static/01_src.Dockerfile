ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-static
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/bs-checksum:1.0 AS recipes
FROM ${REGISTRY}/get/source:latest AS fetch
ARG VERSION
WORKDIR /src
RUN wget --tries=3 -nv -O /tmp/source "https://mirror.marwan.ma/savannah/tinycc/tcc-${VERSION}.tar.bz2" 2>/tmp/download.err || { cat /tmp/download.err >&2; exit 1; }
RUN echo "de23af78fca90ce32dff2dd45b3432b2334740bb9bb7b05bf60fdbfc396ceb9c  /tmp/source" | sha256sum -c -
RUN mkdir -p /src/pkg && tar -xf /tmp/source --strip-components=1 -C /src/pkg
COPY --from=recipes /src/steps/tcc-0.9.27/ /src/recipe/

FROM scratch
COPY --from=fetch /src/ /src/
