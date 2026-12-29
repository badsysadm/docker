ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-native-gmp
ARG VERSION=6.2.1

FROM ${REGISTRY}/src/bootstrap/bs-gmp:6.2.1 AS source
FROM scratch
COPY --from=source /src/ /src/
