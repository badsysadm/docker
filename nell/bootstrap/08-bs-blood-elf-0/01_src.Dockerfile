ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=08-bs-blood-elf-0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/01-bs-hex0:${VERSION} AS source
FROM scratch
COPY --from=source /src/AMD64/ /src/AMD64/
COPY --from=source /src/M2libc/ /src/M2libc/
COPY --from=source /src/M2-Planet/ /src/M2-Planet/
COPY --from=source /src/M2-Mesoplanet/ /src/M2-Mesoplanet/
COPY --from=source /src/mescc-tools/ /src/mescc-tools/
COPY --from=source /src/mescc-tools-extra/ /src/mescc-tools-extra/
