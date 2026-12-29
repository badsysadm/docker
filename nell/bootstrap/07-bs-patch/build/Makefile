CC := tcc
CFLAGS := -static -I . -I /src -DHAVE_DECL_GETENV -DHAVE_DECL_MALLOC -DHAVE_DIRENT_H \
    -DHAVE_LIMITS_H -DHAVE_GETEUID -DHAVE_MKTEMP -DPACKAGE_BUGREPORT= \
    '-Ded_PROGRAM="/nullop"' '-Dmbstate_t=void*' -DRETSIGTYPE=int -DHAVE_MKDIR \
    -DHAVE_RMDIR -DHAVE_FCNTL_H '-DPACKAGE_NAME="patch"' -DHAVE_MALLOC -DHAVE_REALLOC \
    -DSTDC_HEADERS -DHAVE_STRING_H -DHAVE_STDLIB_H
SOURCES := error.c getopt.c getopt1.c addext.c argmatch.c backupfile.c basename.c dirname.c \
    inp.c maketime.c partime.c patch.c pch.c quote.c quotearg.c quotesys.c util.c \
    version.c xmalloc.c

/usr/bin/patch: $(SOURCES)
	$(CC) $(CFLAGS) $^ -o $@
