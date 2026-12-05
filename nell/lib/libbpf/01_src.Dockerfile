ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=libbpf

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.8.0

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/libbpf/libbpf.git /src/libbpf

FROM scratch
COPY --from=build /src/ /src/
