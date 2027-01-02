ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-1
ARG VERSION=1.0
ARG GCC_VERSION=15.2.0
ARG GLIBC_VERSION=2.44
ARG BINUTILS_VERSION=2.47
ARG MAKE_VERSION=4.4.1
ARG BUSYBOX_VERSION=1.36.1

FROM ${REGISTRY}/bin/bootstrap/23-bs-gcc-glibc:${GCC_VERSION} AS gcc
FROM ${REGISTRY}/bin/bootstrap/22-bs-glibc:${GLIBC_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/11-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/10-bs-make:${MAKE_VERSION} AS make
FROM ${REGISTRY}/bin/bootstrap/09-bs-busybox:${BUSYBOX_VERSION} AS busybox
FROM ${REGISTRY}/src/distro/${NAME}:${VERSION} AS build
COPY --from=busybox /target/bin/ /src/busybox/bin/
COPY --from=busybox /target/usr/bin/ /src/busybox/usr/bin/
COPY --from=make /target/ /src/make/
COPY --from=binutils /target/ /src/binutils/
COPY --from=libc /target/ /src/libc/
COPY --from=gcc /target/ /src/gcc/
