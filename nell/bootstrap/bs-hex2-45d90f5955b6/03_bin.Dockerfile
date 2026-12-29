ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=bs-hex2-45d90f5955b6
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
WORKDIR /
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/sys/types.h", "-f", "./M2libc/stddef.h", "-f", "./M2libc/sys/utsname.h", "-f", "./M2libc/amd64/linux/unistd.c", "-f", "./M2libc/amd64/linux/fcntl.c", "-f", "./M2libc/fcntl.c", "-f", "./M2libc/amd64/linux/sys/stat.c", "-f", "./M2libc/ctype.c", "-f", "./M2libc/stdlib.c", "-f", "./M2libc/stdarg.h", "-f", "./M2libc/stdio.h", "-f", "./M2libc/stdio.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/hex2.h", "-f", "./mescc-tools/hex2_linker.c", "-f", "./mescc-tools/hex2_word.c", "-f", "./mescc-tools/hex2.c", "--debug", "-o", "./AMD64/artifact/hex2_linker-2.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./AMD64/artifact/hex2_linker-2.M1", "-o", "./AMD64/artifact/hex2_linker-2-footer.M1"]
RUN ["/AMD64/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "./M2libc/amd64/amd64_defs.M1", "-f", "./M2libc/amd64/libc-full.M1", "-f", "./AMD64/artifact/hex2_linker-2.M1", "-f", "./AMD64/artifact/hex2_linker-2-footer.M1", "-o", "./AMD64/artifact/hex2_linker-2.hex2"]
RUN ["/AMD64/artifact/hex2-1", "--architecture", "amd64", "--little-endian", "--base-address", "0x00600000", "-f", "./M2libc/amd64/ELF-amd64-debug.hex2", "-f", "./AMD64/artifact/hex2_linker-2.hex2", "-o", "./AMD64/bin/hex2"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build hex2 for AMD64"

COPY --from=build /AMD64/artifact/hex0 /target/AMD64/artifact/hex0
COPY --from=build /AMD64/artifact/hex1 /target/AMD64/artifact/hex1
COPY --from=build /AMD64/artifact/hex2-0 /target/AMD64/artifact/hex2-0
COPY --from=build /AMD64/artifact/catm /target/AMD64/artifact/catm
COPY --from=build /AMD64/artifact/M0 /target/AMD64/artifact/M0
COPY --from=build /AMD64/artifact/cc_amd64 /target/AMD64/artifact/cc_amd64
COPY --from=build /AMD64/artifact/M2 /target/AMD64/artifact/M2
COPY --from=build /AMD64/artifact/blood-elf-0 /target/AMD64/artifact/blood-elf-0
COPY --from=build /AMD64/artifact/M1-0 /target/AMD64/artifact/M1-0
COPY --from=build /AMD64/artifact/hex2-1 /target/AMD64/artifact/hex2-1
COPY --from=build /AMD64/bin/M1 /target/AMD64/bin/M1
COPY --from=build /AMD64/bin/hex2 /target/AMD64/bin/hex2
