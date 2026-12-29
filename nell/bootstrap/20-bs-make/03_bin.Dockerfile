ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=20-bs-make
ARG VERSION=3.82

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /steps/make-3.82/build/make-3.82
RUN ["/usr/bin/catm", "config.h"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "getopt.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "getopt1.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-Iglob", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DHAVE_STDINT_H", "ar.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DHAVE_FCNTL_H", "arscan.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DFILE_TIMESTAMP_HI_RES=0", "commands.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DSCCS_GET=\"/nullop\"", "default.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-Iglob", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DHAVE_DIRENT_H", "dir.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "expand.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DFILE_TIMESTAMP_HI_RES=0", "file.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-Dvfork=fork", "function.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "implicit.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DHAVE_DUP2", "-DHAVE_STRCHR", "-Dvfork=fork", "job.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", \
    "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DLOCALEDIR=\"/fake-locale\"", \
    "-DPACKAGE=\"fake-make\"", "-DHAVE_MKTEMP", "-DHAVE_GETCWD", "main.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DHAVE_STRERROR", "-DHAVE_VPRINTF", "-DHAVE_ANSI_COMPILER", "-DHAVE_STDARG_H", "misc.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-Iglob", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DINCLUDEDIR=\"/usr/include\"", "read.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DFILE_TIMESTAMP_HI_RES=0", "-DHAVE_FCNTL_H", "-DLIBDIR=\"/usr/lib\"", "remake.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "rule.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "signame.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "strcache.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "variable.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DVERSION=\"3.82\"", "version.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "vpath.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "hash.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "remote-stub.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-DHAVE_FCNTL_H", "getloadavg.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-Iglob", "-DSTDC_HEADERS", "glob/fnmatch.c"]
RUN ["/usr/bin/tcc", "-c", "-DNO_FLOAT", "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-Iglob", "-DHAVE_STRDUP", "-DHAVE_DIRENT_H", "glob/glob.c"]
RUN ["/usr/bin/tcc", "-static", "-o", "/usr/bin/make", "getopt.o", "getopt1.o", "ar.o", "arscan.o", "commands.o", \
    "default.o", "dir.o", "expand.o", "file.o", "function.o", "implicit.o", "job.o", "main.o", "misc.o", "read.o", \
    "remake.o", "rule.o", "signame.o", "strcache.o", "variable.o", "version.o", "vpath.o", "hash.o", "remote-stub.o", \
    "getloadavg.o", "fnmatch.o", "glob.o"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build make with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
