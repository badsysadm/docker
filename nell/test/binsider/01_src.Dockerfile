ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=binsider

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=0.3.2

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/orhun/binsider.git /src/binsider

FROM scratch
COPY --from=build /src/ /src/
