ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=net-tools

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=2.10

RUN mkdir -p /src/target && \
    git clone -q \
        --single-branch \
        --branch v${VERSION} \
        --depth 1 \
        https://github.com/ecki/net-tools.git \
        /src/net-tools

FROM scratch
COPY --from=build /src/ /src
