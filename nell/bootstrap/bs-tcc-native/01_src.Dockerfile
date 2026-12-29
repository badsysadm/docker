ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-tcc-native
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/bs-tcc-static:0.9.27 AS source
FROM scratch
COPY --from=source /src/ /src/
