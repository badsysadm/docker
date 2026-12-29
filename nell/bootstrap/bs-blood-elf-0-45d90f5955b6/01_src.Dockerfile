ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-blood-elf-0-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/src/bootstrap/bs-hex0-45d90f5955b6:${VERSION} AS source
FROM scratch
COPY --from=source /src/AMD64/ /src/AMD64/
COPY --from=source /src/M2libc/ /src/M2libc/
COPY --from=source /src/M2-Planet/ /src/M2-Planet/
COPY --from=source /src/M2-Mesoplanet/ /src/M2-Mesoplanet/
COPY --from=source /src/mescc-tools/ /src/mescc-tools/
COPY --from=source /src/mescc-tools-extra/ /src/mescc-tools-extra/
COPY --from=source /src/amd64.answers /src/amd64.answers
COPY --from=source /src/after.kaem /src/after.kaem
