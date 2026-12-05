ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=cosign
ARG VERSION=3.1.4
ARG GO_VERSION=1.27.3

FROM ${REGISTRY}/src/security/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/get/dep:latest AS build
ARG GO_VERSION

COPY debian ./debian/
RUN apt-get -qq update
RUN mk-build-deps --install --remove --tool 'apt-get -y -qq -o Dpkg::Options::="--force-confnew"' debian/control

RUN curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" | tar -xz -C /usr/local
RUN update-alternatives --install /usr/bin/go go /usr/local/go/bin/go 100

COPY --from=src_image /src/ /src/

WORKDIR /src/cosign
RUN GOTOOLCHAIN=local go mod vendor
