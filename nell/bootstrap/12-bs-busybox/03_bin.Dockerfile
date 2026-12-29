ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=12-bs-busybox
ARG VERSION=1.36.1

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build
ENV PATH=/usr/bin TMPDIR=/tmp LC_ALL=C KCONFIG_NOTIMESTAMP=1
WORKDIR /tmp
WORKDIR /src/pkg
COPY generate.c /src/generate.c
COPY allno.config /src/pkg/allno.config
COPY common_bufsiz.h /src/pkg/include/common_bufsiz.h
COPY debian/patches /src/patches/
RUN ["/usr/bin/patch", "-s", "-F0", "-Np1", "-i", "/src/patches/_build.patch"]
RUN ["/usr/bin/tcc", "-static", "/src/generate.c", "-o", "/tmp/generate"]
RUN ["/tmp/generate"]
RUN ["/usr/bin/cp", "scripts/kconfig/lex.zconf.c_shipped", "scripts/kconfig/lex.zconf.c"]
RUN ["/usr/bin/cp", "scripts/kconfig/zconf.hash.c_shipped", "scripts/kconfig/zconf.hash.c"]
RUN ["/usr/bin/cp", "scripts/kconfig/zconf.tab.c_shipped", "scripts/kconfig/zconf.tab.c"]
RUN ["/usr/bin/tcc", "-static", "-DKBUILD_NO_NLS", "-Iscripts/kconfig", "scripts/kconfig/conf.c", \
    "scripts/kconfig/zconf.tab.c", "-o", "/tmp/conf"]
RUN ["/tmp/conf", "-n", "Config.in"]
RUN ["/usr/bin/tcc", "-static", "applets/applet_tables.c", "-o", "/tmp/tables"]
RUN ["/tmp/tables", "include/applet_tables.h", "include/NUM_APPLETS.h"]
RUN ["/usr/bin/catm", "include/usage_compressed.h"]
RUN ["/usr/bin/tcc", "-static", "-Iinclude", "-Ilibbb", "-D_GNU_SOURCE", "-include", "features.h", \
    "-DNDEBUG", "-include", "include/autoconf.h", "-include", "/src/version.h", \
    "coreutils/basename.c", "coreutils/cat.c", "coreutils/chmod.c", \
    "coreutils/cp.c", "coreutils/dirname.c", "coreutils/echo.c", "coreutils/env.c", "coreutils/expr.c", \
    "coreutils/install.c", "coreutils/ln.c", "coreutils/ls.c", "coreutils/mkdir.c", "coreutils/mv.c", \
    "coreutils/od.c", "coreutils/printf.c", "coreutils/pwd.c", "coreutils/rm.c", "coreutils/rmdir.c", "coreutils/sleep.c", \
    "coreutils/sort.c", "coreutils/tail.c", "coreutils/test.c", "coreutils/test_ptr_hack.c", "coreutils/touch.c", \
    "coreutils/tr.c", "coreutils/true.c", "coreutils/uniq.c", "editors/awk.c", "editors/cmp.c", \
    "editors/diff.c", "editors/sed.c", "findutils/find.c", "findutils/grep.c", "libbb/appletlib.c", "libbb/ask_confirmation.c", \
    "libbb/auto_string.c", "libbb/bb_cat.c", "libbb/bb_getgroups.c", "libbb/bb_pwd.c", "libbb/bb_strtonum.c", \
    "libbb/common_bufsiz.c", "libbb/compare_string_array.c", "libbb/concat_path_file.c", \
    "libbb/concat_subpath_file.c", "libbb/copy_file.c", "libbb/copyfd.c", "libbb/default_error_retval.c", \
    "libbb/dump.c", "libbb/endofname.c", "libbb/executable.c", "libbb/fclose_nonstdin.c", \
    "libbb/fflush_stdout_and_exit.c", "libbb/full_write.c", "libbb/get_last_path_component.c", \
    "libbb/get_line_from_file.c", "libbb/getopt32.c", "libbb/inode_hash.c", "libbb/isdirectory.c", \
    "libbb/isqrt.c", "libbb/last_char_is.c", "libbb/llist.c", "libbb/make_directory.c", "libbb/messages.c", \
    "libbb/mode_string.c", "libbb/parse_mode.c", "libbb/perror_msg.c", "libbb/perror_nomsg_and_die.c", \
    "libbb/printable_string.c", "libbb/process_escape_sequence.c", "libbb/ptr_to_globals.c", "libbb/read.c", \
    "libbb/read_printf.c", "libbb/recursive_action.c", "libbb/remove_file.c", "libbb/safe_poll.c", \
    "libbb/safe_strncpy.c", "libbb/safe_write.c", "libbb/signals.c", "libbb/single_argv.c", \
    "libbb/skip_whitespace.c", "libbb/sysconf.c", "libbb/time.c", "libbb/u_signal_names.c", "libbb/verror_msg.c", \
    "libbb/vfork_daemon_rexec.c", "libbb/wfopen.c", "libbb/wfopen_input.c", "libbb/xatonum.c", \
    "libbb/xfunc_die.c", "libbb/xfuncs.c", "libbb/xfuncs_printf.c", "libbb/xgetcwd.c", "libbb/xreadlink.c", \
    "libbb/xrealloc_vector.c", "libbb/xregcomp.c", "shell/ash.c", "shell/ash_ptr_hack.c", "shell/math.c", \
    "shell/shell_common.c", "coreutils/libcoreutils/cp_mv_stat.c", "-o", "/usr/bin/busybox"]
RUN ["/usr/bin/busybox", "rm", "-r", "/usr/bin/mkdir", "/usr/bin/cp", "/usr/bin/chmod", "/usr/bin/rm", \
    "/usr/bin/M1", "/usr/bin/M2-Mesoplanet", "/usr/bin/M2-Planet", "/usr/bin/blood-elf", \
    "/usr/bin/catm", "/usr/bin/hex2", "/usr/bin/mes-m2", "/usr/bin/mescc.scm", \
    "/usr/bin/simple-patch", "/usr/bin/tcc-0.9.26", "/usr/bin/tcc-mes", \
    "/usr/include/mes", "/usr/lib/mes", "/usr/lib/linux/x86_64-mes", "/usr/lib/x86_64-mes"]
RUN ["/usr/bin/busybox", "--install", "-s", "/usr/bin"]
WORKDIR /bin
RUN ["/usr/bin/busybox", "ln", "-s", "/usr/bin/busybox", "/bin/sh"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build BusyBox with TinyCC and musl"

COPY --from=build /usr/ /target/usr/
COPY --from=build /bin/ /target/bin/
