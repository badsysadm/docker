ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=17-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
COPY debian/patches /src/patches/
RUN ["/usr/bin/simple-patch", "/mescc.scm.in", "/src/patches/mescc.scm.in-1.before", "/src/patches/mescc.scm.in-1.after"]
RUN ["/usr/bin/simple-patch", "/mescc.scm.in", "/src/patches/mescc.scm.in-2.before", "/src/patches/mescc.scm.in-2.after"]

ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/steps/mes-0.28/build/mes-0.28
ENV GUILE_LOAD_PATH=/steps/mes-0.28/build/mes-0.28/mes/module:/steps/mes-0.28/build/mes-0.28/module:/steps/mes-0.28/build/nyacc-1.00.2/module
ENV MES_ARENA=20000000 MES_MAX_ARENA=20000000

WORKDIR /steps/mes-0.28/build/mes-0.28
RUN ["/usr/bin/cp", "/mescc.scm.in", "/usr/bin/mescc.scm"]
RUN ["/usr/bin/chmod", "755", "/usr/bin/mescc.scm"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "lib/linux/x86_64-mes-mescc/crt1.c", "-o", "lib/x86_64-mes/crt1.o"]
RUN ["/usr/bin/catm", "libc-mini.c", "lib/mes/__init_io.c", "lib/mes/eputs.c", "lib/mes/oputs.c", "lib/mes/globals.c", "lib/stdlib/exit.c", "lib/linux/x86_64-mes-mescc/_exit.c", "lib/linux/x86_64-mes-mescc/_write.c", "lib/stdlib/puts.c", "lib/string/strlen.c"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libc-mini.c"]
RUN ["/usr/bin/cp", "libc-mini.o", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc-mini.a"]
RUN ["/usr/bin/cp", "libc-mini.s", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc-mini.s"]
RUN ["/usr/bin/catm", "libmescc.c", "lib/mes/globals.c", "lib/linux/x86_64-mes-mescc/syscall-internal.c"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libmescc.c"]
RUN ["/usr/bin/cp", "libmescc.o", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libmescc.a"]
RUN ["/usr/bin/cp", "libmescc.s", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libmescc.s"]
RUN ["/usr/bin/catm", "libc.c", "lib/ctype/isnumber.c", "lib/mes/abtol.c", "lib/mes/cast.c", "lib/mes/eputc.c", \
    "lib/mes/fdgetc.c", "lib/mes/fdputc.c", "lib/mes/fdputs.c", "lib/mes/fdungetc.c", "lib/mes/itoa.c", \
    "lib/mes/ltoa.c", "lib/mes/ltoab.c", "lib/mes/mes_open.c", "lib/mes/ntoab.c", "lib/mes/oputc.c", "lib/mes/ultoa.c", \
    "lib/mes/utoa.c", "lib/ctype/isdigit.c", "lib/ctype/isspace.c", "lib/ctype/isxdigit.c", "lib/mes/assert_msg.c", \
    "lib/posix/write.c", "lib/stdlib/atoi.c", "lib/linux/lseek.c", "lib/mes/__assert_fail.c", \
    "lib/mes/__buffered_read.c", "lib/mes/__mes_debug.c", "lib/posix/execv.c", "lib/posix/getcwd.c", \
    "lib/posix/getenv.c", "lib/posix/isatty.c", "lib/posix/open.c", "lib/posix/buffered-read.c", "lib/posix/setenv.c", \
    "lib/posix/wait.c", "lib/dirent/closedir.c", "lib/dirent/opendir.c", "lib/stdio/fgetc.c", "lib/stdio/fputc.c", \
    "lib/stdio/fputs.c", "lib/stdio/getc.c", "lib/stdio/getchar.c", "lib/stdio/putc.c", "lib/stdio/putchar.c", \
    "lib/stdio/ungetc.c", "lib/stdlib/calloc.c", "lib/stdlib/free.c", "lib/stdlib/realloc.c", "lib/string/memchr.c", \
    "lib/string/memcmp.c", "lib/string/memcpy.c", "lib/string/memmove.c", "lib/string/memset.c", "lib/string/strcmp.c", \
    "lib/string/strcpy.c", "lib/string/strncmp.c", "lib/posix/raise.c", "lib/linux/access.c", "lib/linux/brk.c", \
    "lib/linux/chdir.c", "lib/linux/chmod.c", "lib/linux/clock_gettime.c", "lib/linux/dup.c", "lib/linux/dup2.c", \
    "lib/linux/execve.c", "lib/linux/fork.c", "lib/linux/fsync.c", "lib/linux/_getcwd.c", "lib/linux/gettimeofday.c", \
    "lib/linux/ioctl3.c", "lib/linux/malloc.c", "lib/linux/_open3.c", "lib/linux/_read.c", "lib/linux/readdir.c", \
    "lib/linux/rename.c", "lib/linux/time.c", "lib/linux/umask.c", "lib/linux/uname.c", "lib/linux/unlink.c", \
    "lib/linux/utimensat.c", "lib/linux/wait4.c", "lib/linux/waitpid.c", "lib/linux/x86_64-mes-mescc/syscall.c", \
    "lib/linux/getpid.c", "lib/linux/kill.c", "lib/linux/pipe.c", "lib/linux/stat.c", "lib/linux/lstat.c", \
    "lib/linux/mkdir.c", "lib/linux/rmdir.c", "lib/linux/link.c", "lib/linux/symlink.c", "lib/linux/close.c", \
    "lib/linux/nanosleep.c", "lib/linux/fcntl.c", "lib/linux/fstat.c", "lib/linux/getdents.c"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libc.c"]
RUN ["/usr/bin/catm", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.a", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc-mini.a", "libc.o"]
RUN ["/usr/bin/catm", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.s", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc-mini.s", "libc.s"]
RUN ["/usr/bin/catm", "libc+tcc.c", "lib/ctype/islower.c", "lib/ctype/isupper.c", "lib/ctype/tolower.c", \
    "lib/ctype/toupper.c", "lib/mes/abtod.c", "lib/mes/dtoab.c", "lib/mes/search-path.c", "lib/posix/execvp.c", \
    "lib/stdio/fclose.c", "lib/stdio/fdopen.c", "lib/stdio/ferror.c", "lib/stdio/fflush.c", "lib/stdio/fopen.c", \
    "lib/stdio/fprintf.c", "lib/stdio/fread.c", "lib/stdio/fseek.c", "lib/stdio/ftell.c", "lib/stdio/fwrite.c", \
    "lib/stdio/printf.c", "lib/stdio/remove.c", "lib/stdio/snprintf.c", "lib/stdio/sprintf.c", "lib/stdio/sscanf.c", \
    "lib/stdio/vfprintf.c", "lib/stdio/vprintf.c", "lib/stdio/vsnprintf.c", "lib/stdio/vsprintf.c", \
    "lib/stdio/vsscanf.c", "lib/stdlib/abort.c", "lib/stdlib/qsort.c", "lib/stdlib/strtod.c", "lib/stdlib/strtof.c", \
    "lib/stdlib/strtol.c", "lib/stdlib/strtold.c", "lib/stdlib/strtoll.c", "lib/stdlib/strtoul.c", \
    "lib/stdlib/strtoull.c", "lib/string/memmem.c", "lib/string/strcat.c", "lib/string/strchr.c", "lib/string/strlwr.c", \
    "lib/string/strncpy.c", "lib/string/strrchr.c", "lib/string/strstr.c", "lib/string/strupr.c", \
    "lib/stub/sigaction.c", "lib/stub/ldexp.c", "lib/stub/mprotect.c", "lib/stub/localtime.c", "lib/stub/sigemptyset.c", \
    "lib/x86_64-mes-mescc/setjmp.c", "lib/linux/close.c", "lib/linux/rmdir.c", "lib/linux/stat.c"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libc+tcc.c"]
RUN ["/usr/bin/catm", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.a", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.a", "libc+tcc.o"]
RUN ["/usr/bin/catm", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.s", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.s", "libc+tcc.s"]
RUN ["/usr/bin/mkdir", "/usr/lib/linux", "/usr/include/mes/mes", "/usr/include/mes/sys", "/usr/include/mes/linux", "/usr/include/mes/arch"]
RUN ["/usr/bin/mkdir", "/usr/lib/x86_64-mes", "/usr/lib/linux/x86_64-mes", "/usr/include/mes/linux/x86_64"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.a", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.a", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libmescc.a", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.s", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.s", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libmescc.s", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/x86_64.M1", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/crt1.o", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/crt1.s", "/usr/lib/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/linux/x86_64-mes/elf64-footer-single-main.hex2", "/usr/lib/linux/x86_64-mes/"]
RUN ["/usr/bin/cp", "/steps/mes-0.28/build/mes-0.28/lib/linux/x86_64-mes/elf64-header.hex2", "/usr/lib/linux/x86_64-mes/"]
RUN ["/usr/bin/cp", "include/alloca.h", "/usr/include/mes/alloca.h"]
RUN ["/usr/bin/cp", "include/argz.h", "/usr/include/mes/argz.h"]
RUN ["/usr/bin/cp", "include/ar.h", "/usr/include/mes/ar.h"]
RUN ["/usr/bin/cp", "include/assert.h", "/usr/include/mes/assert.h"]
RUN ["/usr/bin/cp", "include/ctype.h", "/usr/include/mes/ctype.h"]
RUN ["/usr/bin/cp", "include/dirent.h", "/usr/include/mes/dirent.h"]
RUN ["/usr/bin/cp", "include/dirstream.h", "/usr/include/mes/dirstream.h"]
RUN ["/usr/bin/cp", "include/dlfcn.h", "/usr/include/mes/dlfcn.h"]
RUN ["/usr/bin/cp", "include/endian.h", "/usr/include/mes/endian.h"]
RUN ["/usr/bin/cp", "include/errno.h", "/usr/include/mes/errno.h"]
RUN ["/usr/bin/cp", "include/fcntl.h", "/usr/include/mes/fcntl.h"]
RUN ["/usr/bin/cp", "include/features.h", "/usr/include/mes/features.h"]
RUN ["/usr/bin/cp", "include/float.h", "/usr/include/mes/float.h"]
RUN ["/usr/bin/cp", "include/getopt.h", "/usr/include/mes/getopt.h"]
RUN ["/usr/bin/cp", "include/grp.h", "/usr/include/mes/grp.h"]
RUN ["/usr/bin/cp", "include/inttypes.h", "/usr/include/mes/inttypes.h"]
RUN ["/usr/bin/cp", "include/libgen.h", "/usr/include/mes/libgen.h"]
RUN ["/usr/bin/cp", "include/limits.h", "/usr/include/mes/limits.h"]
RUN ["/usr/bin/cp", "include/locale.h", "/usr/include/mes/locale.h"]
RUN ["/usr/bin/cp", "include/math.h", "/usr/include/mes/math.h"]
RUN ["/usr/bin/cp", "include/memory.h", "/usr/include/mes/memory.h"]
RUN ["/usr/bin/cp", "include/pwd.h", "/usr/include/mes/pwd.h"]
RUN ["/usr/bin/cp", "include/setjmp.h", "/usr/include/mes/setjmp.h"]
RUN ["/usr/bin/cp", "include/signal.h", "/usr/include/mes/signal.h"]
RUN ["/usr/bin/cp", "include/stdarg.h", "/usr/include/mes/stdarg.h"]
RUN ["/usr/bin/cp", "include/linux/x86_64/signal.h", "/usr/include/mes/arch/signal.h"]
RUN ["/usr/bin/cp", "include/stdbool.h", "/usr/include/mes/stdbool.h"]
RUN ["/usr/bin/cp", "include/stddef.h", "/usr/include/mes/stddef.h"]
RUN ["/usr/bin/cp", "include/stdint.h", "/usr/include/mes/stdint.h"]
RUN ["/usr/bin/cp", "include/stdio.h", "/usr/include/mes/stdio.h"]
RUN ["/usr/bin/cp", "include/stdlib.h", "/usr/include/mes/stdlib.h"]
RUN ["/usr/bin/cp", "include/stdnoreturn.h", "/usr/include/mes/stdnoreturn.h"]
RUN ["/usr/bin/cp", "include/string.h", "/usr/include/mes/string.h"]
RUN ["/usr/bin/cp", "include/strings.h", "/usr/include/mes/strings.h"]
RUN ["/usr/bin/cp", "include/termio.h", "/usr/include/mes/termio.h"]
RUN ["/usr/bin/cp", "include/time.h", "/usr/include/mes/time.h"]
RUN ["/usr/bin/cp", "include/unistd.h", "/usr/include/mes/unistd.h"]
RUN ["/usr/bin/cp", "include/arch/kernel-stat.h", "/usr/include/mes/arch/kernel-stat.h"]
RUN ["/usr/bin/cp", "include/arch/syscall.h", "/usr/include/mes/arch/syscall.h"]
RUN ["/usr/bin/cp", "include/linux/syscall.h", "/usr/include/mes/linux/syscall.h"]
RUN ["/usr/bin/cp", "include/linux/x86_64/syscall.h", "/usr/include/mes/linux/x86_64/syscall.h"]
RUN ["/usr/bin/cp", "include/mes/builtins.h", "/usr/include/mes/mes/builtins.h"]
RUN ["/usr/bin/catm", "/usr/include/mes/mes/config.h"]
RUN ["/usr/bin/cp", "include/mes/constants.h", "/usr/include/mes/mes/constants.h"]
RUN ["/usr/bin/cp", "include/mes/lib.h", "/usr/include/mes/mes/lib.h"]
RUN ["/usr/bin/cp", "include/mes/lib-cc.h", "/usr/include/mes/mes/lib-cc.h"]
RUN ["/usr/bin/cp", "include/mes/lib-mini.h", "/usr/include/mes/mes/lib-mini.h"]
RUN ["/usr/bin/cp", "include/mes/mes.h", "/usr/include/mes/mes/mes.h"]
RUN ["/usr/bin/cp", "include/mes/symbols.h", "/usr/include/mes/mes/symbols.h"]
RUN ["/usr/bin/cp", "include/sys/cdefs.h", "/usr/include/mes/sys/cdefs.h"]
RUN ["/usr/bin/cp", "include/sys/dir.h", "/usr/include/mes/sys/dir.h"]
RUN ["/usr/bin/cp", "include/sys/file.h", "/usr/include/mes/sys/file.h"]
RUN ["/usr/bin/cp", "include/sys/ioctl.h", "/usr/include/mes/sys/ioctl.h"]
RUN ["/usr/bin/cp", "include/sys/mman.h", "/usr/include/mes/sys/mman.h"]
RUN ["/usr/bin/cp", "include/sys/param.h", "/usr/include/mes/sys/param.h"]
RUN ["/usr/bin/cp", "include/sys/resource.h", "/usr/include/mes/sys/resource.h"]
RUN ["/usr/bin/cp", "include/sys/select.h", "/usr/include/mes/sys/select.h"]
RUN ["/usr/bin/cp", "include/sys/stat.h", "/usr/include/mes/sys/stat.h"]
RUN ["/usr/bin/cp", "include/sys/timeb.h", "/usr/include/mes/sys/timeb.h"]
RUN ["/usr/bin/cp", "include/sys/time.h", "/usr/include/mes/sys/time.h"]
RUN ["/usr/bin/cp", "include/sys/times.h", "/usr/include/mes/sys/times.h"]
RUN ["/usr/bin/cp", "include/sys/types.h", "/usr/include/mes/sys/types.h"]
RUN ["/usr/bin/cp", "include/sys/ucontext.h", "/usr/include/mes/sys/ucontext.h"]
RUN ["/usr/bin/cp", "include/sys/user.h", "/usr/include/mes/sys/user.h"]
RUN ["/usr/bin/cp", "include/sys/wait.h", "/usr/include/mes/sys/wait.h"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build MesCC and its x86_64 C runtime"

COPY --from=build /usr/ /target/usr/
COPY --from=build /steps/mes-0.28/build/ /target/steps/mes-0.28/build/
