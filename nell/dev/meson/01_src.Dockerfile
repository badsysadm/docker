ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=meson

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=1.12.1

RUN git clone -q --single-branch --branch "${VERSION}" --depth 1 \
    https://github.com/mesonbuild/meson.git /src/meson

FROM scratch
COPY --from=build /src/ /src/
