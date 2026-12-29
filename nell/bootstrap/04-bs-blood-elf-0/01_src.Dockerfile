ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-blood-elf-0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/01-bs-stage0-amd64:${VERSION} AS source
FROM scratch
COPY --from=source /src/AMD64/ /src/AMD64/
COPY --from=source /src/M2libc/ /src/M2libc/
COPY --from=source /src/mescc-tools/ /src/mescc-tools/
