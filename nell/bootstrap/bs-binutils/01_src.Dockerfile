ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-binutils
ARG VERSION=2.41

FROM ${REGISTRY}/src/bootstrap/bs-binutils-cross:2.41 AS source
FROM scratch
COPY --from=source /src/ /src/
