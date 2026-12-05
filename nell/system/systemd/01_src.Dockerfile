ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=systemd

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=262.2

RUN mkdir -p /src/systemd /src/target

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/systemd/systemd.git /src/systemd

FROM scratch
COPY --from=build /src/ /src/
