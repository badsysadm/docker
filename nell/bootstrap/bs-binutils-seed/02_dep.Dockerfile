ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-binutils-seed
ARG VERSION=2.30

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/bs-tcc-native:0.9.27 AS tcc-native-image
FROM scratch AS build
COPY --from=tcc-native-image /target/ /
COPY --from=src_image /src/ /src/
