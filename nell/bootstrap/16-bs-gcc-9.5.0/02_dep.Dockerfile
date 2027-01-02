ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=16-bs-gcc-9.5.0
ARG VERSION=9.5.0
ARG GCC_VERSION=4.7.4
ARG MUSL_VERSION=1.2.5
ARG SCHEME_TOOLS_VERSION=1.0
ARG MAKE_VERSION=4.4.1

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/bootstrap/14-bs-gcc-${GCC_VERSION}:${GCC_VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/15-bs-musl-${MUSL_VERSION}-gcc:${MUSL_VERSION} AS libc
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM ${REGISTRY}/bin/bootstrap/09a-bs-make:${MAKE_VERSION} AS make
FROM scratch AS build
COPY --from=compiler /target/ /
COPY --from=libc /target/ /
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
COPY --from=make /target/usr/bin/make /tools/make
