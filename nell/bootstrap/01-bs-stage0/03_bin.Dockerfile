ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=01-bs-stage0
ARG VERSION=45d90f5955b6907dc6cdea9ebafce558359edcd3

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
WORKDIR /

# hex0, hex1, hex2-0, catm, M0
RUN ["/hex0-seed", "./AMD64/hex0_AMD64.hex0", "./AMD64/artifact/hex0"]
RUN ["/AMD64/artifact/hex0", "./AMD64/hex1_AMD64.hex0", "./AMD64/artifact/hex1"]
RUN ["/AMD64/artifact/hex1", "./AMD64/hex2_AMD64.hex1", "./AMD64/artifact/hex2-0"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/catm_AMD64.hex2", "./AMD64/artifact/catm"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M0.hex2", "./AMD64/ELF-amd64.hex2", "./AMD64/M0_AMD64.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/M0.hex2", "./AMD64/artifact/M0"]

# cc_amd64
RUN ["/AMD64/artifact/M0", "./AMD64/cc_amd64.M1", "./AMD64/artifact/cc_amd64.hex2"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/cc_amd64-0.hex2", "./AMD64/ELF-amd64.hex2", "./AMD64/artifact/cc_amd64.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/cc_amd64-0.hex2", "./AMD64/artifact/cc_amd64"]

# M2
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M2-0.c", "./M2libc/amd64/linux/bootstrap.c", "./M2-Planet/cc.h", "./M2libc/bootstrappable.c", "./M2-Planet/cc_globals.c", "./M2-Planet/cc_reader.c", "./M2-Planet/cc_strings.c", "./M2-Planet/cc_types.c", "./M2-Planet/cc_emit.c", "./M2-Planet/cc_core.c", "./M2-Planet/cc_macro.c", "./M2-Planet/cc.c"]
RUN ["/AMD64/artifact/cc_amd64", "./AMD64/artifact/M2-0.c", "./AMD64/artifact/M2-0.M1"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M2-0-0.M1", "./AMD64/amd64_defs.M1", "./AMD64/libc-core.M1", "./AMD64/artifact/M2-0.M1"]
RUN ["/AMD64/artifact/M0", "./AMD64/artifact/M2-0-0.M1", "./AMD64/artifact/M2-0.hex2"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M2-0-0.hex2", "./AMD64/ELF-amd64.hex2", "./AMD64/artifact/M2-0.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/M2-0-0.hex2", "./AMD64/artifact/M2"]

# blood-elf-0
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/amd64/linux/bootstrap.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/stringify.c", "-f", "./mescc-tools/blood-elf.c", "--bootstrap-mode", "-o", "./AMD64/artifact/blood-elf-0.M1"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/blood-elf-0-0.M1", "./M2libc/amd64/amd64_defs.M1", "./M2libc/amd64/libc-core.M1", "./AMD64/artifact/blood-elf-0.M1"]
RUN ["/AMD64/artifact/M0", "./AMD64/artifact/blood-elf-0-0.M1", "./AMD64/artifact/blood-elf-0.hex2"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/blood-elf-0-0.hex2", "./M2libc/amd64/ELF-amd64.hex2", "./AMD64/artifact/blood-elf-0.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/blood-elf-0-0.hex2", "./AMD64/artifact/blood-elf-0"]

# M1-0
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/amd64/linux/bootstrap.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/stringify.c", "-f", "./mescc-tools/M1-macro.c", "--bootstrap-mode", "--debug", "-o", "./AMD64/artifact/M1-macro-0.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./AMD64/artifact/M1-macro-0.M1", "-o", "./AMD64/artifact/M1-macro-0-footer.M1"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M1-macro-0-0.M1", "./M2libc/amd64/amd64_defs.M1", "./M2libc/amd64/libc-core.M1", "./AMD64/artifact/M1-macro-0.M1", "./AMD64/artifact/M1-macro-0-footer.M1"]
RUN ["/AMD64/artifact/M0", "./AMD64/artifact/M1-macro-0-0.M1", "./AMD64/artifact/M1-macro-0.hex2"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/M1-macro-0-0.hex2", "./M2libc/amd64/ELF-amd64-debug.hex2", "./AMD64/artifact/M1-macro-0.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/M1-macro-0-0.hex2", "./AMD64/artifact/M1-0"]

# hex2-1
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/sys/types.h", "-f", "./M2libc/stddef.h", "-f", "./M2libc/sys/utsname.h", "-f", "./M2libc/amd64/linux/unistd.c", "-f", "./M2libc/amd64/linux/fcntl.c", "-f", "./M2libc/fcntl.c", "-f", "./M2libc/amd64/linux/sys/stat.c", "-f", "./M2libc/ctype.c", "-f", "./M2libc/stdlib.c", "-f", "./M2libc/stdarg.h", "-f", "./M2libc/stdio.h", "-f", "./M2libc/stdio.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/hex2.h", "-f", "./mescc-tools/hex2_linker.c", "-f", "./mescc-tools/hex2_word.c", "-f", "./mescc-tools/hex2.c", "--debug", "-o", "./AMD64/artifact/hex2_linker-1.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./AMD64/artifact/hex2_linker-1.M1", "-o", "./AMD64/artifact/hex2_linker-1-footer.M1"]
RUN ["/AMD64/artifact/M1-0", "--architecture", "amd64", "--little-endian", "-f", "./M2libc/amd64/amd64_defs.M1", "-f", "./M2libc/amd64/libc-full.M1", "-f", "./AMD64/artifact/hex2_linker-1.M1", "-f", "./AMD64/artifact/hex2_linker-1-footer.M1", "-o", "./AMD64/artifact/hex2_linker-1.hex2"]
RUN ["/AMD64/artifact/catm", "./AMD64/artifact/hex2_linker-1-0.hex2", "./M2libc/amd64/ELF-amd64-debug.hex2", "./AMD64/artifact/hex2_linker-1.hex2"]
RUN ["/AMD64/artifact/hex2-0", "./AMD64/artifact/hex2_linker-1-0.hex2", "./AMD64/artifact/hex2-1"]

# M1
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/sys/types.h", "-f", "./M2libc/stddef.h", "-f", "./M2libc/amd64/linux/fcntl.c", "-f", "./M2libc/fcntl.c", "-f", "./M2libc/sys/utsname.h", "-f", "./M2libc/amd64/linux/unistd.c", "-f", "./M2libc/stdarg.h", "-f", "./M2libc/string.c", "-f", "./M2libc/ctype.c", "-f", "./M2libc/stdlib.c", "-f", "./M2libc/stdio.h", "-f", "./M2libc/stdio.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/stringify.c", "-f", "./mescc-tools/M1-macro.c", "--debug", "-o", "./AMD64/artifact/M1-macro-1.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./AMD64/artifact/M1-macro-1.M1", "-o", "./AMD64/artifact/M1-macro-1-footer.M1"]
RUN ["/AMD64/artifact/M1-0", "--architecture", "amd64", "--little-endian", "-f", "./M2libc/amd64/amd64_defs.M1", "-f", "./M2libc/amd64/libc-full.M1", "-f", "./AMD64/artifact/M1-macro-1.M1", "-f", "./AMD64/artifact/M1-macro-1-footer.M1", "-o", "./AMD64/artifact/M1-macro-1.hex2"]
RUN ["/AMD64/artifact/hex2-1", "--architecture", "amd64", "--little-endian", "--base-address", "0x00600000", "-f", "./M2libc/amd64/ELF-amd64-debug.hex2", "-f", "./AMD64/artifact/M1-macro-1.hex2", "-o", "./AMD64/bin/M1"]

# hex2
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "./M2libc/sys/types.h", "-f", "./M2libc/stddef.h", "-f", "./M2libc/sys/utsname.h", "-f", "./M2libc/amd64/linux/unistd.c", "-f", "./M2libc/amd64/linux/fcntl.c", "-f", "./M2libc/fcntl.c", "-f", "./M2libc/amd64/linux/sys/stat.c", "-f", "./M2libc/ctype.c", "-f", "./M2libc/stdlib.c", "-f", "./M2libc/stdarg.h", "-f", "./M2libc/stdio.h", "-f", "./M2libc/stdio.c", "-f", "./M2libc/bootstrappable.c", "-f", "./mescc-tools/hex2.h", "-f", "./mescc-tools/hex2_linker.c", "-f", "./mescc-tools/hex2_word.c", "-f", "./mescc-tools/hex2.c", "--debug", "-o", "./AMD64/artifact/hex2_linker-2.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./AMD64/artifact/hex2_linker-2.M1", "-o", "./AMD64/artifact/hex2_linker-2-footer.M1"]
RUN ["/AMD64/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "./M2libc/amd64/amd64_defs.M1", "-f", "./M2libc/amd64/libc-full.M1", "-f", "./AMD64/artifact/hex2_linker-2.M1", "-f", "./AMD64/artifact/hex2_linker-2-footer.M1", "-o", "./AMD64/artifact/hex2_linker-2.hex2"]
RUN ["/AMD64/artifact/hex2-1", "--architecture", "amd64", "--little-endian", "--base-address", "0x00600000", "-f", "./M2libc/amd64/ELF-amd64-debug.hex2", "-f", "./AMD64/artifact/hex2_linker-2.hex2", "-o", "./AMD64/bin/hex2"]

# M2-Mesoplanet, blood-elf, M2-Planet, mescc-tools-extra
WORKDIR /AMD64
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "../M2libc/sys/types.h", "-f", "../M2libc/stddef.h", "-f", "../M2libc/amd64/linux/fcntl.c", "-f", "../M2libc/fcntl.c", "-f", "../M2libc/sys/utsname.h", "-f", "../M2libc/amd64/linux/unistd.c", "-f", "../M2libc/amd64/linux/sys/stat.c", "-f", "../M2libc/ctype.c", "-f", "../M2libc/stdlib.c", "-f", "../M2libc/stdarg.h", "-f", "../M2libc/stdio.h", "-f", "../M2libc/stdio.c", "-f", "../M2libc/string.c", "-f", "../M2libc/bootstrappable.c", "-f", "../M2-Mesoplanet/cc.h", "-f", "../M2-Mesoplanet/cc_globals.c", "-f", "../M2-Mesoplanet/cc_env.c", "-f", "../M2-Mesoplanet/cc_reader.c", "-f", "../M2-Mesoplanet/cc_spawn.c", "-f", "../M2-Mesoplanet/cc_core.c", "-f", "../M2-Mesoplanet/cc_macro.c", "-f", "../M2-Mesoplanet/cc.c", "--debug", "-o", "./artifact/M2-Mesoplanet-1.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--little-endian", "--64", "-f", "./artifact/M2-Mesoplanet-1.M1", "-o", "./artifact/M2-Mesoplanet-1-footer.M1"]
RUN ["/AMD64/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "../M2libc/amd64/amd64_defs.M1", "-f", "../M2libc/amd64/libc-full.M1", "-f", "./artifact/M2-Mesoplanet-1.M1", "-f", "./artifact/M2-Mesoplanet-1-footer.M1", "-o", "./artifact/M2-Mesoplanet-1.hex2"]
RUN ["/AMD64/bin/hex2", "--architecture", "amd64", "--little-endian", "--base-address", "0x00600000", "-f", "../M2libc/amd64/ELF-amd64-debug.hex2", "-f", "./artifact/M2-Mesoplanet-1.hex2", "-o", "./bin/M2-Mesoplanet"]
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "../M2libc/sys/types.h", "-f", "../M2libc/stddef.h", "-f", "../M2libc/amd64/linux/fcntl.c", "-f", "../M2libc/fcntl.c", "-f", "../M2libc/sys/utsname.h", "-f", "../M2libc/amd64/linux/unistd.c", "-f", "../M2libc/ctype.c", "-f", "../M2libc/stdlib.c", "-f", "../M2libc/stdarg.h", "-f", "../M2libc/stdio.h", "-f", "../M2libc/stdio.c", "-f", "../M2libc/bootstrappable.c", "-f", "../mescc-tools/stringify.c", "-f", "../mescc-tools/blood-elf.c", "--debug", "-o", "./artifact/blood-elf-1.M1"]
RUN ["/AMD64/artifact/blood-elf-0", "--64", "--little-endian", "-f", "./artifact/blood-elf-1.M1", "-o", "./artifact/blood-elf-1-footer.M1"]
RUN ["/AMD64/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "../M2libc/amd64/amd64_defs.M1", "-f", "../M2libc/amd64/libc-full.M1", "-f", "./artifact/blood-elf-1.M1", "-f", "./artifact/blood-elf-1-footer.M1", "-o", "./artifact/blood-elf-1.hex2"]
RUN ["/AMD64/bin/hex2", "--architecture", "amd64", "--little-endian", "--base-address", "0x00600000", "-f", "../M2libc/amd64/ELF-amd64-debug.hex2", "-f", "./artifact/blood-elf-1.hex2", "-o", "./bin/blood-elf"]
RUN ["/AMD64/artifact/M2", "--architecture", "amd64", "-f", "../M2libc/sys/types.h", "-f", "../M2libc/stddef.h", "-f", "../M2libc/sys/utsname.h", "-f", "../M2libc/amd64/linux/unistd.c", "-f", "../M2libc/amd64/linux/fcntl.c", "-f", "../M2libc/fcntl.c", "-f", "../M2libc/ctype.c", "-f", "../M2libc/stdlib.c", "-f", "../M2libc/stdarg.h", "-f", "../M2libc/stdio.h", "-f", "../M2libc/stdio.c", "-f", "../M2libc/bootstrappable.c", "-f", "../M2-Planet/cc.h", "-f", "../M2-Planet/cc_globals.c", "-f", "../M2-Planet/cc_reader.c", "-f", "../M2-Planet/cc_strings.c", "-f", "../M2-Planet/cc_types.c", "-f", "../M2-Planet/cc_emit.c", "-f", "../M2-Planet/cc_core.c", "-f", "../M2-Planet/cc_macro.c", "-f", "../M2-Planet/cc.c", "--debug", "-o", "./artifact/M2-1.M1"]
RUN ["/AMD64/bin/blood-elf", "--little-endian", "--64", "-f", "./artifact/M2-1.M1", "-o", "./artifact/M2-1-footer.M1"]
RUN ["/AMD64/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "../M2libc/amd64/amd64_defs.M1", "-f", "../M2libc/amd64/libc-full.M1", "-f", "./artifact/M2-1.M1", "-f", "./artifact/M2-1-footer.M1", "-o", "./artifact/M2-1.hex2"]
RUN ["/AMD64/bin/hex2", "--architecture", "amd64", "--little-endian", "--base-address", "0x00600000", "-f", "../M2libc/amd64/ELF-amd64-debug.hex2", "-f", "./artifact/M2-1.hex2", "-o", "./bin/M2-Planet"]
ENV PATH=/AMD64/bin M2LIBC_PATH=/M2libc TMPDIR=/AMD64/artifact
WORKDIR /mescc-tools-extra
RUN ["/AMD64/bin/M2-Mesoplanet", "--operating-system", "Linux", "--architecture", "amd64", "-f", "mkdir.c", "-o", "/AMD64/bin/mkdir"]
RUN ["/AMD64/bin/M2-Mesoplanet", "--operating-system", "Linux", "--architecture", "amd64", "-f", "catm.c", "-o", "/AMD64/bin/catm"]
RUN ["/AMD64/bin/M2-Mesoplanet", "--operating-system", "Linux", "--architecture", "amd64", "-f", "cp.c", "-o", "/AMD64/bin/cp"]
RUN ["/AMD64/bin/M2-Mesoplanet", "--operating-system", "Linux", "--architecture", "amd64", "-f", "chmod.c", "-o", "/AMD64/bin/chmod"]
RUN ["/AMD64/bin/M2-Mesoplanet", "--operating-system", "Linux", "--architecture", "amd64", "-f", "rm.c", "-o", "/AMD64/bin/rm"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build Stage0 tools for GNU Mes on AMD64"

COPY --from=build /AMD64/bin/M1 /target/usr/bin/M1
COPY --from=build /AMD64/bin/M2-Mesoplanet /target/usr/bin/M2-Mesoplanet
COPY --from=build /AMD64/bin/M2-Planet /target/usr/bin/M2-Planet
COPY --from=build /AMD64/bin/blood-elf /target/usr/bin/blood-elf
COPY --from=build /AMD64/bin/catm /target/usr/bin/catm
COPY --from=build /AMD64/bin/chmod /target/usr/bin/chmod
COPY --from=build /AMD64/bin/cp /target/usr/bin/cp
COPY --from=build /AMD64/bin/hex2 /target/usr/bin/hex2
COPY --from=build /AMD64/bin/mkdir /target/usr/bin/mkdir
COPY --from=build /AMD64/bin/rm /target/usr/bin/rm
COPY --from=build /M2libc/ /target/M2libc/
