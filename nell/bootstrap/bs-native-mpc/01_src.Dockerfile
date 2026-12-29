ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-native-mpc
ARG VERSION=1.2.1

FROM ${REGISTRY}/src/bootstrap/bs-mpc:1.2.1 AS source
FROM scratch
COPY --from=source /src/ /src/
