ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-tcc-0.9.27-musl
ARG VERSION=0.9.27

FROM ${REGISTRY}/src/bootstrap/16-bs-tcc-0.9.27-mes:0.9.27 AS source
FROM scratch
COPY --from=source /src/steps/tcc-0.9.27/build/tcc-0.9.27/ /src/pkg/
COPY --from=source /src/steps/tcc-0.9.27/patches/ /src/recipe/patches/
