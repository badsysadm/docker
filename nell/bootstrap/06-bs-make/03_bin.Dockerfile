ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=06-bs-make
ARG VERSION=3.82

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /tmp
WORKDIR /src/pkg
RUN ["/usr/bin/catm", "config.h"]
RUN ["/usr/bin/tcc", "-static", "-o", "/usr/bin/make", "-DNO_FLOAT", "-DHAVE_WAITPID", "-DHAVE_SYS_WAIT_H", \
    "-DHAVE_STRING_H", "-DHAVE_UNISTD_H", "-DHAVE_ALLOCA_H", "-DHAVE_STDLIB_H", "-include", "string.h", "-I.", "-Iglob", \
    "-DHAVE_INTTYPES_H", "-DHAVE_SA_RESTART", "-DHAVE_STDINT_H", "-DHAVE_FCNTL_H", \
    "-DFILE_TIMESTAMP_HI_RES=0", "-DSCCS_GET=\"get\"", "-DHAVE_DIRENT_H", "-Dvfork=fork", \
    "-DHAVE_DUP2", "-DHAVE_STRCHR", "-DLOCALEDIR=\"/usr/share/locale\"", "-DPACKAGE=\"make\"", \
    "-DHAVE_MKTEMP", "-DHAVE_GETCWD", "-DHAVE_STRERROR", "-DHAVE_VPRINTF", "-DHAVE_ANSI_COMPILER", \
    "-DHAVE_STDARG_H", "-DINCLUDEDIR=\"/usr/include\"", "-DLIBDIR=\"/usr/lib\"", "-DVERSION=\"3.82\"", \
    "-DSTDC_HEADERS", "-DHAVE_STRDUP", "getopt.c", "getopt1.c", "ar.c", "arscan.c", "commands.c", \
    "default.c", "dir.c", "expand.c", "file.c", "function.c", "implicit.c", "job.c", "main.c", \
    "misc.c", "read.c", "remake.c", "rule.c", "signame.c", "strcache.c", "variable.c", "version.c", \
    "vpath.c", "hash.c", "remote-stub.c", "getloadavg.c", "glob/fnmatch.c", "glob/glob.c"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build make with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
