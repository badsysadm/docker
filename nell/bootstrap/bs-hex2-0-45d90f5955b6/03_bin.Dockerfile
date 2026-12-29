ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-hex2-0-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
WORKDIR /
RUN ["/AMD64/artifact/hex1", "./AMD64/hex2_AMD64.hex1", "./AMD64/artifact/hex2-0"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build hex2-0 for AMD64"

COPY --from=build /AMD64/artifact/hex0 /target/AMD64/artifact/hex0
COPY --from=build /AMD64/artifact/hex1 /target/AMD64/artifact/hex1
COPY --from=build /AMD64/artifact/hex2-0 /target/AMD64/artifact/hex2-0
