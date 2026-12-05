ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=flex

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.6.4

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/westes/flex.git /src/flex

FROM scratch
COPY --from=build /src/ /src/
