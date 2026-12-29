ARG REGISTRY=oci.badsysadm.local:80
ARG NAME=07-bs-patch
ARG VERSION=2.5.9

FROM ${REGISTRY}/dep/bootstrap/${NAME}:${VERSION} AS build

ENV PATH=/usr/bin TMPDIR=/tmp

WORKDIR /src/pkg
RUN ["/usr/bin/tcc", "-static", "-I", ".", "-I", "/src", "-DHAVE_DECL_GETENV", "-DHAVE_DECL_MALLOC", \
    "-DHAVE_DIRENT_H", "-DHAVE_LIMITS_H", "-DHAVE_GETEUID", "-DHAVE_MKTEMP", "-DPACKAGE_BUGREPORT=", \
    "-Ded_PROGRAM=\"/nullop\"", "-Dmbstate_t=void*", "-DRETSIGTYPE=int", "-DHAVE_MKDIR", "-DHAVE_RMDIR", \
    "-DHAVE_FCNTL_H", "-DPACKAGE_NAME=\"patch\"", "-DHAVE_MALLOC", "-DHAVE_REALLOC", "-DSTDC_HEADERS", \
    "-DHAVE_STRING_H", "-DHAVE_STDLIB_H", "error.c", "getopt.c", "getopt1.c", "addext.c", "argmatch.c", \
    "backupfile.c", "basename.c", "dirname.c", "inp.c", "maketime.c", "partime.c", "patch.c", "pch.c", \
    "quote.c", "quotearg.c", "quotesys.c", "util.c", "version.c", "xmalloc.c", "-o", "/usr/bin/patch"]

FROM scratch AS bundle
ARG NAME
ARG VERSION
ARG AUTHORS="Egor Artemov <me@badsysadm.com>"
LABEL org.opencontainers.image.title="${NAME}"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.authors="${AUTHORS}"
LABEL org.opencontainers.image.description="Build patch with TinyCC and Mes libc"

COPY --from=build /usr/ /target/usr/
