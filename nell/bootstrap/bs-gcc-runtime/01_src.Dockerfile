ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-gcc-runtime
ARG VERSION=15.2.0

FROM ${REGISTRY}/src/bootstrap/bs-gcc-cross:15.2.0 AS source
FROM scratch
COPY --from=source /src/ /src/
