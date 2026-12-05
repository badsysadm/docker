ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=etcd
ARG VERSION=3.7.4

FROM ${REGISTRY}/dep/db/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

ENV GOOS=linux GOARCH=amd64 CGO_ENABLED=0
ENV GOTOOLCHAIN=local GOPROXY=off GOSUMDB=off
ENV GO_BUILD_FLAGS="-mod=vendor -buildvcs=false"

WORKDIR /src/etcd

RUN ./scripts/build.sh

RUN install -D -m 0755 -t /src/target/usr/bin \
    bin/etcd bin/etcdctl bin/etcdutl

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Distributed key-value store with administrative tools"

COPY --from=build /src/target/ /target/
