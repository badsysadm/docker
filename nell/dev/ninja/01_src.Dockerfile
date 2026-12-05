ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=ninja

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.13.2

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/ninja-build/ninja.git /src/ninja

FROM scratch
COPY --from=build /src/ /src/
