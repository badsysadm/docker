ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=24-bs-gcc-glibc
ARG VERSION=15.2.0
ARG GLIBC_VERSION=2.44
ARG BINUTILS_VERSION=2.47
ARG MAKE_VERSION=4.4.1
ARG FLEX_VERSION=2.6.4
ARG BUSYBOX_VERSION=1.36.1
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/23-bs-glibc:${GLIBC_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/19-bs-gcc-${VERSION}:${VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/11-bs-binutils:${BINUTILS_VERSION} AS binutils
FROM ${REGISTRY}/bin/bootstrap/10-bs-make:${MAKE_VERSION} AS make
FROM ${REGISTRY}/bin/bootstrap/09-bs-busybox:${BUSYBOX_VERSION} AS busybox
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM ${REGISTRY}/bin/bootstrap/15-bs-flex:${FLEX_VERSION} AS flex
FROM scratch AS build
COPY --from=busybox /target/bin/ /bin/
COPY --from=busybox /target/usr/bin/ /usr/bin/
COPY --from=binutils /target/ /
COPY --from=libc /target/ /
COPY --from=compiler /target/usr/bin/ /usr/bin/
COPY --from=compiler /target/usr/lib/gcc/ /usr/lib/gcc/
COPY --from=compiler /target/usr/libexec/gcc/ /usr/libexec/gcc/
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
COPY --from=make /target/usr/bin/make /tools/make
COPY --from=flex /target/usr/bin/flex /tools/flex
