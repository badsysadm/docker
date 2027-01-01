ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/06-bs-tcc-${VERSION}-mes:${VERSION} AS source
FROM scratch
COPY --from=source /src/ /src/
