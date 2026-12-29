ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/src/bootstrap/15-bs-mes:${VERSION} AS source
FROM scratch
COPY --from=source /src/steps/mes-0.28/build/mes-0.28/scripts/mescc.scm.in /src/mescc.scm.in
