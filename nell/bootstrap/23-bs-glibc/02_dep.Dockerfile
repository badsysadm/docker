ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=23-bs-glibc
ARG VERSION=2.44
ARG PYTHON_VERSION=3.11.17
ARG GAWK_VERSION=5.4.1
ARG BISON_VERSION=3.8.2
ARG GCC_VERSION=15.2.0
ARG MUSL_VERSION=1.2.5
ARG BINUTILS_VERSION=2.47
ARG BUSYBOX_VERSION=1.36.1
ARG SCHEME_TOOLS_VERSION=1.0
ARG MAKE_VERSION=4.4.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/22-bs-python:${PYTHON_VERSION} AS python
FROM ${REGISTRY}/bin/bootstrap/21-bs-gawk:${GAWK_VERSION} AS gawk
FROM ${REGISTRY}/bin/bootstrap/20-bs-bison:${BISON_VERSION} AS bison
FROM ${REGISTRY}/bin/bootstrap/19-bs-gcc-${GCC_VERSION}:${GCC_VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/17-bs-musl-${MUSL_VERSION}-gcc:${MUSL_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/11-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/09-bs-busybox:${BUSYBOX_VERSION} AS busybox
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM ${REGISTRY}/bin/bootstrap/10-bs-make:${MAKE_VERSION} AS make
FROM scratch AS build
COPY --from=busybox /target/ /
COPY --from=binutils /target/ /
COPY --from=libc /target/ /
COPY --from=compiler /target/ /
COPY --from=bison /target/ /
COPY --from=gawk /target/ /
COPY --from=python /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
COPY --from=make /target/usr/bin/make /tools/make
