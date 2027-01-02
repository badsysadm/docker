ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-1
ARG VERSION=1.0
ARG BINUTILS_VERSION=2.47
ARG MUSL_VERSION=1.2.5
ARG GCC_VERSION=15.2.0

FROM ${REGISTRY}/bin/bootstrap/11-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/16-bs-musl-${MUSL_VERSION}-gcc:${MUSL_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/18-bs-gcc-${GCC_VERSION}:${GCC_VERSION} AS gcc
FROM ${REGISTRY}/src/distro/${NAME}:${VERSION} AS build
COPY --from=binutils /target/ /src/binutils/
COPY --from=libc /target/ /src/libc/
COPY --from=gcc /target/ /src/gcc/
