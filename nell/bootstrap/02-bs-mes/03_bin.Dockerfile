ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=02-bs-mes
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp

COPY src/ /src/
WORKDIR /bootstrap/mes
RUN ["/usr/bin/cp", "/config.h", "include/mes/config.h"]
RUN ["/usr/bin/mkdir", "include/arch"]
RUN ["/usr/bin/cp", "include/linux/x86_64/kernel-stat.h", "include/arch/kernel-stat.h"]
RUN ["/usr/bin/cp", "include/linux/x86_64/signal.h", "include/arch/signal.h"]
RUN ["/usr/bin/cp", "include/linux/x86_64/syscall.h", "include/arch/syscall.h"]
RUN ["/usr/bin/rm", "mes/module/mes/psyntax.pp", "mes/module/mes/psyntax.pp.header"]
RUN ["/usr/bin/cp", "mes/module/srfi/srfi-9-struct.mes", "mes/module/srfi/srfi-9.mes"]
RUN ["/usr/bin/cp", "mes/module/srfi/srfi-9/gnu-struct.mes", "mes/module/srfi/srfi-9/gnu.mes"]
RUN ["/usr/bin/mkdir", "-p", "m2"]
RUN ["/usr/bin/catm", "m2/libc.c", \
    "include/mes/config.h", "include/mes/lib-mini.h", "include/mes/lib.h", "lib/linux/x86_64-mes-m2/crt1.c", \
    "lib/mes/__init_io.c", "lib/linux/x86_64-mes-m2/_exit.c", "lib/linux/x86_64-mes-m2/_write.c", "lib/mes/globals.c", \
    "lib/m2/cast.c", "lib/stdlib/exit.c", "lib/mes/write.c", "include/linux/x86_64/syscall.h", \
    "lib/linux/x86_64-mes-m2/syscall.c", "lib/stub/__raise.c", "lib/linux/brk.c", "lib/linux/malloc.c", \
    "lib/string/memset.c", "lib/string/memcpy.c", "lib/linux/_read.c", "/src/read.c", \
    "lib/mes/fdgetc.c", "lib/stdio/getchar.c", "lib/stdio/putchar.c", "include/errno.h", \
    "include/fcntl.h", "lib/linux/_open3.c", "lib/linux/close.c", "lib/linux/open.c", \
    "lib/mes/mes_open.c", "lib/string/strlen.c", "lib/mes/eputs.c", "lib/mes/fdputc.c", \
    "lib/mes/eputc.c", "include/time.h", "include/sys/time.h", "include/m2/types.h", \
    "include/sys/types.h", "include/sys/utsname.h", "include/mes/constants.h", "include/mes/mes.h", \
    "include/mes/builtins.h", "include/mes/symbols.h", "lib/mes/__assert_fail.c", "lib/mes/assert_msg.c", \
    "lib/mes/fdputc.c", "lib/string/strncmp.c", "lib/posix/getenv.c", "lib/mes/fdputs.c", \
    "lib/mes/ntoab.c", "lib/ctype/isdigit.c", "lib/ctype/isxdigit.c", "lib/ctype/isspace.c", \
    "lib/ctype/isnumber.c", "lib/mes/abtol.c", "lib/stdlib/atoi.c", "lib/stdlib/free.c", \
    "lib/stdlib/realloc.c", "lib/string/strcpy.c", "lib/mes/itoa.c", "lib/mes/ltoa.c", \
    "lib/mes/fdungetc.c"]
RUN ["/usr/bin/catm", "m2/mes.c", \
    "lib/linux/access.c", "include/linux/m2/kernel-stat.h", "include/sys/stat.h", "lib/linux/chmod.c", \
    "lib/linux/ioctl3.c", "include/sys/ioctl.h", "lib/m2/isatty.c", "include/signal.h", \
    "lib/linux/fork.c", "lib/m2/execve.c", "lib/m2/execv.c", "include/sys/resource.h", \
    "lib/linux/wait4.c", "lib/linux/waitpid.c", "lib/linux/gettimeofday.c", "lib/linux/clock_gettime.c", \
    "lib/m2/time.c", "lib/linux/_getcwd.c", "include/limits.h", "lib/m2/getcwd.c", \
    "lib/linux/dup.c", "lib/linux/dup2.c", "lib/string/strcmp.c", "lib/string/memcmp.c", \
    "lib/linux/uname.c", "lib/linux/unlink.c", "src/builtins.c", "src/core.c", \
    "src/display.c", "src/eval-apply.c", "src/gc.c", "src/hash.c", \
    "src/lib.c", "src/math.c", "/src/patch-output.c", "/src/ports.c", "src/mes.c", \
    "src/module.c", "src/posix.c", "src/reader.c", "src/string.c", \
    "src/struct.c", "src/symbol.c", "src/variable.c", "src/compiler.c", \
    "src/vector.c"]
RUN ["/usr/bin/M2-Planet", "--debug", "--architecture", "amd64", "-D", "__x86_64__=1", "-D", "__linux__=1", "-f", "m2/libc.c", "-f", "lib/posix/setenv.c", "-f", "m2/mes.c", "-o", "/src/mes.M1"]
RUN ["/usr/bin/blood-elf", "--64", "--little-endian", "-f", "/src/mes.M1", "-o", "/src/mes.blood-elf-M1"]
RUN ["/usr/bin/M1", "--architecture", "amd64", "--little-endian", "-f", "lib/m2/x86_64/x86_64_defs.M1", "-f", "lib/x86_64-mes/x86_64.M1", "-f", "lib/linux/x86_64-mes-m2/crt1.M1", "-f", "/src/mes.M1", "-f", "/src/mes.blood-elf-M1", "-o", "/src/mes.hex2"]
RUN ["/usr/bin/mkdir", "-p", "bin"]
RUN ["/usr/bin/hex2", "--architecture", "amd64", "--little-endian", "--base-address", "0x8048000", "-f", "lib/m2/x86_64/ELF-x86_64.hex2", "-f", "/src/mes.hex2", "-o", "bin/mes-m2"]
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
COPY --from=build /bootstrap/ /target/bootstrap/
