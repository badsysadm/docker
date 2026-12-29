CC := tcc-0.9.26
CFLAGS := -static -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    -DCONFIG_USE_LIBGCC=1 '-DTCC_VERSION="0.9.27"' \
    '-DCONFIG_TCCDIR="/usr/lib/mes/tcc"' '-DCONFIG_TCC_CRTPREFIX="/usr/lib/mes"' \
    '-DCONFIG_TCC_ELFINTERP="/mes/loader"' '-DCONFIG_TCC_LIBPATHS="/usr/lib/mes:/usr/lib/mes/tcc"' \
    '-DCONFIG_TCC_SYSINCLUDEPATHS="/usr/include/mes"' '-DTCC_LIBGCC="/usr/lib/mes/libc.a"'

PATCHES := /src/recipe/patches

.PHONY: /usr/bin/tcc
/usr/bin/tcc: tcc.c config.h
	$(CC) $(CFLAGS) -o $@ $<

config.h: /src/patches/_build.patch
	patch -s -Np1 -i $(PATCHES)/dont-skip-weak-symbols-ar.patch
	patch -s -Np1 -i $(PATCHES)/ignore-static-inside-array.patch
	patch -s -F0 -Np1 -i $<
	catm $@
