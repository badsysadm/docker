ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=04-bs-mescc
ARG VERSION=0.28

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp
ENV MES_PREFIX=/steps/mes-0.28/build/mes-0.28
ENV GUILE_LOAD_PATH=/steps/mes-0.28/build/mes-0.28/mes/module:/steps/mes-0.28/build/mes-0.28/module:/steps/mes-0.28/build/nyacc-1.00.2/module
ENV MES_ARENA=20000000 MES_MAX_ARENA=20000000

WORKDIR /steps/mes-0.28/build/mes-0.28
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-L", "lib", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "lib/linux/x86_64-mes-mescc/crt1.c", "-o", "lib/x86_64-mes/crt1.o"]
RUN ["/usr/bin/catm", "libc-mini.c", "lib/mes/__init_io.c", "lib/mes/eputs.c", "lib/mes/oputs.c", "lib/mes/globals.c", "lib/stdlib/exit.c", "lib/linux/x86_64-mes-mescc/_exit.c", "lib/linux/x86_64-mes-mescc/_write.c", "lib/stdlib/puts.c", "lib/string/strlen.c"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-L", "lib", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libc-mini.c"]
RUN ["/usr/bin/cp", "libc-mini.o", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc-mini.a"]
RUN ["/usr/bin/cp", "libc-mini.s", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc-mini.s"]
RUN ["/usr/bin/catm", "libmescc.c", "lib/mes/globals.c", "lib/linux/x86_64-mes-mescc/syscall-internal.c"]
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-L", "lib", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libmescc.c"]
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
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-L", "lib", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libc.c"]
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
RUN ["/usr/bin/mes-m2", "-e", "main", "/usr/bin/mescc.scm", "-L", "lib", "-D", "HAVE_CONFIG_H=1", "-I", "include", "-I", "include/linux/x86_64", "-c", "libc+tcc.c"]
RUN ["/usr/bin/catm", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.a", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.a", "libc+tcc.o"]
RUN ["/usr/bin/catm", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.s", "/steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.s", "libc+tcc.s"]
RUN ["/usr/bin/mkdir", "/usr/include/mes/mes"]
RUN ["/usr/bin/catm", "/usr/include/mes/mes/config.h"]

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
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/*.h /target/usr/include/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/arch/*.h /target/usr/include/mes/arch/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/linux/syscall.h /target/usr/include/mes/linux/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/linux/x86_64/syscall.h /target/usr/include/mes/linux/x86_64/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/builtins.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/constants.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/lib*.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/mes.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/mes/symbols.h /target/usr/include/mes/mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/include/sys/cdefs.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/dir.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/file.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/ioctl.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/mman.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/param.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/resource.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/select.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/stat.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/timeb.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/time.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/times.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/types.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/ucontext.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/user.h \
    /steps/mes-0.28/build/mes-0.28/include/sys/wait.h /target/usr/include/mes/sys/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/crt1.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libc+tcc.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/libmescc.* /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/x86_64-mes/x86_64.M1 /target/usr/lib/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/linux/x86_64-mes/elf64-header.hex2 /target/usr/lib/linux/x86_64-mes/
COPY --from=build /steps/mes-0.28/build/mes-0.28/lib/linux/x86_64-mes/elf64-footer-single-main.hex2 /target/usr/lib/linux/x86_64-mes/
