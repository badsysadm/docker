ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=vault
ARG VERSION=2.2.1

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build

# All toolchains and dependencies are supplied by the dep image.
ENV GOOS=linux GOARCH=amd64 CGO_ENABLED=0
ENV GOTOOLCHAIN=local GOPROXY=off GOSUMDB=off
ENV npm_config_offline=true

COPY debian/patches /src/patches/
RUN git -C /src/vault apply /src/patches/_ui-reproducible-build.patch

WORKDIR /src/vault/ui

RUN pnpm run build

WORKDIR /src/vault

RUN mkdir -p /src/target/usr/bin \
    && go build -mod=vendor -trimpath -buildvcs=false \
        -tags "vault ui" \
        -o /src/target/usr/bin/vault ./command/server/cmd

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="HashiCorp Vault server with embedded Web UI"

COPY --from=build /src/target/ /target/
