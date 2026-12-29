ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=11-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/09-bs-tcc-0.9.27-mes:0.9.27 AS source
FROM scratch
COPY --from=source /src/ /src/
