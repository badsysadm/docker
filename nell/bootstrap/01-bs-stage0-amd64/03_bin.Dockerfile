ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=01-bs-stage0-amd64
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
WORKDIR /
RUN ["/hex0-seed", "./AMD64/hex0_AMD64.hex0", "./AMD64/artifact/hex0"]
RUN ["/AMD64/artifact/hex0", "./AMD64/hex1_AMD64.hex0", "./AMD64/artifact/hex1"]
RUN ["/AMD64/artifact/hex1", "./AMD64/hex2_AMD64.hex1", "./AMD64/artifact/hex2-0"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/catm_AMD64.hex2", "./AMD64/artifact/catm"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M0.hex2", "./AMD64/ELF-amd64.hex2", "./AMD64/M0_AMD64.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/M0.hex2", "./AMD64/artifact/M0"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build hex2-0, catm and M0 for AMD64"

COPY --from=build /AMD64/artifact/hex2-0 /target/AMD64/artifact/hex2-0
COPY --from=build /AMD64/artifact/catm /target/AMD64/artifact/catm
COPY --from=build /AMD64/artifact/M0 /target/AMD64/artifact/M0
