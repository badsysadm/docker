ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=15-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /steps/mes-0.28/build
RUN ["/usr/bin/cp", "../files/config.h", "/steps/mes-0.28/build/mes-0.28/include/mes"]

WORKDIR /steps/mes-0.28/build/mes-0.28
RUN ["/usr/bin/mkdir", "include/arch"]
RUN ["/usr/bin/cp", "include/linux/x86_64/kernel-stat.h", "include/arch/kernel-stat.h"]
RUN ["/usr/bin/cp", "include/linux/x86_64/signal.h", "include/arch/signal.h"]
RUN ["/usr/bin/cp", "include/linux/x86_64/syscall.h", "include/arch/syscall.h"]
RUN ["/usr/bin/rm", "mes/module/mes/psyntax.pp", "mes/module/mes/psyntax.pp.header"]
RUN ["/usr/bin/cp", "mes/module/srfi/srfi-9-struct.mes", "mes/module/srfi/srfi-9.mes"]
RUN ["/usr/bin/cp", "mes/module/srfi/srfi-9/gnu-struct.mes", "mes/module/srfi/srfi-9/gnu.mes"]
RUN ["/usr/bin/mkdir", "-p", "m2"]
RUN ["/usr/bin/M2-Planet", "--debug", "--architecture", "amd64", "-D", "__x86_64__=1", "-D", "__linux__=1", "-f", \
    "include/mes/config.h", "-f", "include/mes/lib-mini.h", "-f", "include/mes/lib.h", "-f", \
    "lib/linux/x86_64-mes-m2/crt1.c", "-f", "lib/mes/__init_io.c", "-f", "lib/linux/x86_64-mes-m2/_exit.c", "-f", \
    "lib/linux/x86_64-mes-m2/_write.c", "-f", "lib/mes/globals.c", "-f", "lib/m2/cast.c", "-f", "lib/stdlib/exit.c", \
    "-f", "lib/mes/write.c", "-f", "include/linux/x86_64/syscall.h", "-f", "lib/linux/x86_64-mes-m2/syscall.c", "-f", \
    "lib/stub/__raise.c", "-f", "lib/linux/brk.c", "-f", "lib/linux/malloc.c", "-f", "lib/string/memset.c", "-f", \
    "lib/linux/read.c", "-f", "lib/mes/fdgetc.c", "-f", "lib/stdio/getchar.c", "-f", "lib/stdio/putchar.c", "-f", \
    "lib/stub/__buffered_read.c", "-f", "include/errno.h", "-f", "include/fcntl.h", "-f", "lib/linux/_open3.c", "-f", \
    "lib/linux/open.c", "-f", "lib/mes/mes_open.c", "-f", "lib/string/strlen.c", "-f", "lib/mes/eputs.c", "-f", \
    "lib/mes/fdputc.c", "-f", "lib/mes/eputc.c", "-f", "include/time.h", "-f", "include/sys/time.h", "-f", \
    "include/m2/types.h", "-f", "include/sys/types.h", "-f", "include/sys/utsname.h", "-f", "include/mes/constants.h", \
    "-f", "include/mes/mes.h", "-f", "include/mes/builtins.h", "-f", "include/mes/symbols.h", "-f", \
    "lib/mes/__assert_fail.c", "-f", "lib/mes/assert_msg.c", "-f", "lib/mes/fdputc.c", "-f", "lib/string/strncmp.c", \
    "-f", "lib/posix/getenv.c", "-f", "lib/mes/fdputs.c", "-f", "lib/mes/ntoab.c", "-f", "lib/ctype/isdigit.c", "-f", \
    "lib/ctype/isxdigit.c", "-f", "lib/ctype/isspace.c", "-f", "lib/ctype/isnumber.c", "-f", "lib/mes/abtol.c", "-f", \
    "lib/stdlib/atoi.c", "-f", "lib/string/memcpy.c", "-f", "lib/stdlib/free.c", "-f", "lib/stdlib/realloc.c", "-f", \
    "lib/string/strcpy.c", "-f", "lib/mes/itoa.c", "-f", "lib/mes/ltoa.c", "-f", "lib/mes/fdungetc.c", "-f", \
    "lib/posix/setenv.c", "-f", "lib/linux/access.c", "-f", "include/linux/m2/kernel-stat.h", "-f", \
    "include/sys/stat.h", "-f", "lib/linux/chmod.c", "-f", "lib/linux/ioctl3.c", "-f", "include/sys/ioctl.h", "-f", \
    "lib/m2/isatty.c", "-f", "include/signal.h", "-f", "lib/linux/fork.c", "-f", "lib/m2/execve.c", "-f", \
    "lib/m2/execv.c", "-f", "include/sys/resource.h", "-f", "lib/linux/wait4.c", "-f", "lib/linux/waitpid.c", "-f", \
    "lib/linux/gettimeofday.c", "-f", "lib/linux/clock_gettime.c", "-f", "lib/m2/time.c", "-f", "lib/linux/_getcwd.c", \
    "-f", "include/limits.h", "-f", "lib/m2/getcwd.c", "-f", "lib/linux/dup.c", "-f", "lib/linux/dup2.c", "-f", \
    "lib/string/strcmp.c", "-f", "lib/string/memcmp.c", "-f", "lib/linux/uname.c", "-f", "lib/linux/unlink.c", "-f", \
    "src/builtins.c", "-f", "src/core.c", "-f", "src/display.c", "-f", "src/eval-apply.c", "-f", "src/gc.c", "-f", \
    "src/hash.c", "-f", "src/lib.c", "-f", "src/math.c", "-f", "src/mes.c", "-f", "src/module.c", "-f", "src/posix.c", \
    "-f", "src/reader.c", "-f", "src/string.c", "-f", "src/struct.c", "-f", "src/symbol.c", "-f", "src/variable.c", \
    "-f", "src/compiler.c", "-f", "src/vector.c", "-o", "m2/mes.M1"]
RUN ["/usr/bin/blood-elf", "--64", "--little-endian", "-f", "m2/mes.M1", "-o", "m2/mes.blood-elf-M1"]
RUN ["/usr/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "lib/m2/x86_64/x86_64_defs.M1", "-f", "lib/x86_64-mes/x86_64.M1", "-f", "lib/linux/x86_64-mes-m2/crt1.M1", "-f", "m2/mes.M1", "-f", "m2/mes.blood-elf-M1", "-o", "m2/mes.hex2"]
RUN ["/usr/bin/mkdir", "-p", "bin"]
RUN ["/usr/bin/hex2", "--architecture", "amd64", "--little-endian", "--base-address", "0x8048000", "-f", "lib/m2/x86_64/ELF-x86_64.hex2", "-f", "m2/mes.hex2", "-o", "bin/mes-m2"]
RUN ["/usr/bin/cp", "bin/mes-m2", "/usr/bin/mes-m2"]
RUN ["/usr/bin/chmod", "755", "/usr/bin/mes-m2"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Compile the GNU Mes interpreter with M2-Planet"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
