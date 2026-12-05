ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=kmod

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=34.2

RUN mkdir -p /src/kmod /src/target

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://git.kernel.org/pub/scm/utils/kernel/kmod/kmod.git /src/kmod

FROM scratch
COPY --from=build /src/ /src/
