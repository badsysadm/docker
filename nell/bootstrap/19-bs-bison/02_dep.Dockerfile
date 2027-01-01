ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=19-bs-bison
ARG VERSION=3.8.2
ARG BOOTSTRAP_VERSION=1.0
ARG BUSYBOX_VERSION=1.36.1
ARG SCHEME_TOOLS_VERSION=1.0

FROM ${REGISTRY}/src/bootstrap/${NAME}:${VERSION} AS src_image
FROM ${REGISTRY}/bin/distro/bootstrap-1:${BOOTSTRAP_VERSION} AS compiler
FROM ${REGISTRY}/bin/bootstrap/09-bs-busybox:${BUSYBOX_VERSION} AS busybox
FROM ${REGISTRY}/bin/bootstrap/03-bs-scheme-tools:${SCHEME_TOOLS_VERSION} AS scheme
FROM scratch AS build
COPY --from=busybox /target/usr/bin/busybox /usr/bin/busybox
COPY --from=busybox /target/bin/ /bin/
COPY --from=compiler /target/ /
RUN ["/usr/bin/busybox", "--install", "-s", "/usr/bin"]
COPY --from=src_image /src/ /src/
COPY --from=scheme /target/tools/ /tools/
ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
ENV MES_ARENA=16000000 MES_MAX_STRING=2097152
