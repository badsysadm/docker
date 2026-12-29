ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=18-bs-musl-1.2.5-gcc
ARG VERSION=1.2.5

FROM ${REGISTRY}/src/bootstrap/10-bs-musl-1.2.5-tcc:${VERSION} AS source
FROM scratch
COPY --from=source /src/pkg/ /src/pkg/
