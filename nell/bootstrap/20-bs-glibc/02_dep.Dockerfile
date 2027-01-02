ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-glibc
ARG VERSION=2.44
ARG BISON_VERSION=3.8.2
ARG GCC_VERSION=15.2.0
ARG MUSL_VERSION=1.2.5
ARG BINUTILS_VERSION=2.47
ARG BUSYBOX_VERSION=1.36.1
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/19-bs-bison:${BISON_VERSION} AS bison
FROM ${REGISTRY}/bin/bootstrap/17-bs-gcc-${GCC_VERSION}:${GCC_VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/15-bs-musl-${MUSL_VERSION}-gcc:${MUSL_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/10-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/09-bs-busybox:${BUSYBOX_VERSION} AS busybox
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=busybox /target/ /
COPY --from=binutils /target/ /
COPY --from=libc /target/ /
COPY --from=compiler /target/ /
COPY --from=bison /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
ENV PATH=/tools:/usr/bin:/bin
ENV LC_ALL=C TZ=UTC SOURCE_DATE_EPOCH=1 CONFIG_SHELL=/bin/sh
WORKDIR /tmp
COPY build/ /src/bootstrap/
COPY debian/patches/ /src/patches/
WORKDIR /src/pkg
RUN /tools/patch /src/patches/_build.patch
RUN sh /src/bootstrap/headers.sh
