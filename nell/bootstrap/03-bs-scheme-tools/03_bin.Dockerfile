ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=03-bs-scheme-tools
ARG VERSION=1.0

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV MES_PREFIX=/tools GUILE_LOAD_PATH=/tools/mes/module:/tools/module
WORKDIR /bootstrap/mes
COPY debian/patches/ /src/patches/
RUN ["/usr/bin/mes-m2", "/tools/patch.scm", "/src/patches/setenv-string-buffer-overflow.patch", "/src/patches/setenv-environ-buffer-overflow.patch", "/src/patches/rename-file.patch", "/src/patches/patch-file-operations.patch", "/src/patches/close-loaded-modules.patch"]
RUN ["/usr/bin/M2-Planet", "--debug", "--architecture", "amd64", "-D", "__x86_64__=1", "-D", "__linux__=1", "-f", "m2/libc.c", "-f", "lib/posix/setenv.c", "-f", "m2/mes.c", "-o", "m2/mes.M1"]
RUN ["/usr/bin/blood-elf", "--64", "--little-endian", "-f", "m2/mes.M1", "-o", "m2/mes.blood-elf-M1"]
RUN ["/usr/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "lib/m2/x86_64/x86_64_defs.M1", "-f", "lib/x86_64-mes/x86_64.M1", "-f", "lib/linux/x86_64-mes-m2/crt1.M1", "-f", "m2/mes.M1", "-f", "m2/mes.blood-elf-M1", "-o", "m2/mes.hex2"]
RUN ["/usr/bin/hex2", "--architecture", "amd64", "--little-endian", "--base-address", "0x8048000", "-f", "lib/m2/x86_64/ELF-x86_64.hex2", "-f", "m2/mes.hex2", "-o", "/tools/mes-m2"]
RUN ["/usr/bin/chmod", "755", "/tools/mes-m2"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Scheme tools for bootstrap commands, unified diffs and Makefiles"

COPY --from=build /tools/ /target/
COPY --from=build /bootstrap/mes/lib/posix/setenv.c /target/setenv.c
