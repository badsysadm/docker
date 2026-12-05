ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=openssl

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=3.6.5

RUN BRANCH="openssl-${VERSION}" && \
    git clone -q --single-branch --branch "${BRANCH}" --depth 1 \
        https://github.com/openssl/openssl.git /src/openssl

FROM scratch
COPY --from=build /src/ /src/
