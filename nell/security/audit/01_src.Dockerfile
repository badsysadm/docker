ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=audit

FROM ${REGISTRY}/get/source:latest AS build
ARG VERSION=4.2.1

RUN git clone -q --single-branch --branch "v${VERSION}" --depth 1 \
    https://github.com/linux-audit/audit-userspace.git /src/audit

FROM scratch
COPY --from=build /src/ /src/
