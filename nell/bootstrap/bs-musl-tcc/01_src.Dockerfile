ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-musl-tcc
ARG VERSION=1.1.24

FROM ${REGISTRY}/src/bootstrap/bs-musl-seed:1.1.24 AS source
FROM scratch
COPY --from=source /src/ /src/
