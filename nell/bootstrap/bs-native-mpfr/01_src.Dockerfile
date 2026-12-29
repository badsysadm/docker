ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-native-mpfr
ARG VERSION=4.1.0

FROM ${REGISTRY}/src/bootstrap/bs-mpfr:4.1.0 AS source
FROM scratch
COPY --from=source /src/ /src/
