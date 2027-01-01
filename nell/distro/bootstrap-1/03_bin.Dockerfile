ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-1
ARG VERSION=1.0

FROM ${REGISTRY}/dep/distro/${NAME}:${VERSION} AS build
FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Initial x86_64 toolchain with GCC, GNU Binutils and static musl"

COPY --from=build /src/binutils/ /target/
COPY --from=build /src/libc/ /target/
COPY --from=build /src/gcc/ /target/
