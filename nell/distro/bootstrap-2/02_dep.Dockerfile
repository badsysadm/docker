ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bootstrap-2
ARG VERSION=1.0
ARG GLIBC_VERSION=2.44
ARG BINUTILS_VERSION=2.47
ARG GCC_VERSION=16.2.0
ARG BASH_VERSION=5.3
ARG COREUTILS_VERSION=9.13
ARG FINDUTILS_VERSION=4.11.0
ARG DIFFUTILS_VERSION=3.12
ARG GREP_VERSION=3.12
ARG SED_VERSION=4.9
ARG GAWK_VERSION=5.4.1
ARG MAKE_VERSION=4.4.1
ARG PATCH_VERSION=2.8.1
ARG M4_VERSION=1.4.21
ARG BISON_VERSION=3.8.2

FROM ${REGISTRY}/bin/system/glibc:${GLIBC_VERSION} AS glibc
FROM ${REGISTRY}/bin/utils/binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/dev/gcc:${GCC_VERSION} AS gcc
FROM ${REGISTRY}/bin/usr/bash:${BASH_VERSION} AS bash
FROM ${REGISTRY}/bin/utils/coreutils:${COREUTILS_VERSION} AS coreutils
FROM ${REGISTRY}/bin/utils/findutils:${FINDUTILS_VERSION} AS findutils
FROM ${REGISTRY}/bin/utils/diffutils:${DIFFUTILS_VERSION} AS diffutils
FROM ${REGISTRY}/bin/utils/grep:${GREP_VERSION} AS grep
FROM ${REGISTRY}/bin/utils/sed:${SED_VERSION} AS sed
FROM ${REGISTRY}/bin/utils/gawk:${GAWK_VERSION} AS gawk
FROM ${REGISTRY}/bin/dev/make:${MAKE_VERSION} AS make
FROM ${REGISTRY}/bin/dev/patch:${PATCH_VERSION} AS patch
FROM ${REGISTRY}/bin/dev/m4:${M4_VERSION} AS m4
FROM ${REGISTRY}/bin/dev/bison:${BISON_VERSION} AS bison
FROM ${REGISTRY}/src/distro/${NAME}:${VERSION} AS build
COPY --from=glibc /target/ /src/glibc/
COPY --from=binutils /target/ /src/binutils/
COPY --from=gcc /target/ /src/gcc/
COPY --from=bash /target/ /src/bash/
COPY --from=coreutils /target/ /src/coreutils/
COPY --from=findutils /target/ /src/findutils/
COPY --from=diffutils /target/ /src/diffutils/
COPY --from=grep /target/ /src/grep/
COPY --from=sed /target/ /src/sed/
COPY --from=gawk /target/ /src/gawk/
COPY --from=make /target/ /src/make/
COPY --from=patch /target/ /src/patch/
COPY --from=m4 /target/ /src/m4/
COPY --from=bison /target/ /src/bison/
