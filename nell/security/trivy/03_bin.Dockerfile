ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=trivy
ARG VERSION=0.76.2

FROM ${REGISTRY}/dep/security/${NAME}:${VERSION} AS dep_image

FROM dep_image AS build
ARG VERSION

ENV GOOS=linux GOARCH=amd64 CGO_ENABLED=0
ENV GOTOOLCHAIN=local GOPROXY=off GOSUMDB=off

WORKDIR /src/trivy

RUN go build -mod=vendor -buildvcs=false -trimpath \
    -ldflags "-s -w -X github.com/aquasecurity/trivy/pkg/version/app.ver=${VERSION}" \
    -o /src/target/usr/bin/trivy ./cmd/trivy

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"

LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Vulnerability, misconfiguration and secret scanner"

COPY --from=build /src/target/ /target/
