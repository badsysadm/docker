CC := tcc-0.9.26
CFLAGS := -static -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    '-DTCC_VERSION="0.9.27"' '-DCONFIG_TCCDIR="/usr/lib/tcc"' \
    '-DCONFIG_TCC_CRTPREFIX="/usr/lib"' '-DCONFIG_TCC_LIBPATHS="/usr/lib:/usr/lib/tcc"' \
    '-DCONFIG_TCC_SYSINCLUDEPATHS="/usr/lib/tcc/include:/usr/include"'
PATCHES := /src/recipe/patches

.PHONY: /usr/bin/tcc
/usr/bin/tcc: /tmp/tcc /usr/lib/tcc/libtcc1.a
	/tmp/tcc $(CFLAGS) -o $@ tcc.c

/tmp/tcc: tcc.c config.h
	$(CC) $(CFLAGS) -o $@ $<

config.h:
	patch -s -Np1 -i $(PATCHES)/dont-skip-weak-symbols-ar.patch
	patch -s -Np1 -i $(PATCHES)/ignore-static-inside-array.patch
	patch -s -Np1 -i $(PATCHES)/static-link.patch
	catm $@
	patch -s -F0 -Np1 -i /src/patches/_build.patch

/usr/lib/tcc/libtcc1.a: libtcc1.o alloca86_64.o va_list.o
	$(CC) -ar cr $@ $^

libtcc1.o: lib/libtcc1.c config.h
	$(CC) -c -DTCC_TARGET_X86_64=1 $<

alloca86_64.o: lib/alloca86_64.S
	$(CC) -c $<

va_list.o: lib/va_list.c
	$(CC) -c $<
