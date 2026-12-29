CC := tcc-bootstrap
CFLAGS := -static -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    '-DTCC_VERSION="$(VERSION)"' '-DCONFIG_TCCDIR="/usr/lib/tcc"' \
    '-DCONFIG_TCC_CRTPREFIX="/usr/lib"' '-DCONFIG_TCC_LIBPATHS="/usr/lib:/usr/lib/tcc"' \
    '-DCONFIG_TCC_SYSINCLUDEPATHS="/usr/lib/tcc/include:/usr/include"'

.PHONY: /usr/bin/tcc
/usr/bin/tcc: /tmp/tcc /usr/lib/tcc/libtcc1.a
	/tmp/tcc $(CFLAGS) -o $@ tcc.c

/tmp/tcc: tcc.c config.h
	$(CC) $(CFLAGS) -o $@ $<

config.h:
	catm $@

/usr/lib/tcc/libtcc1.a: libtcc1.o alloca86_64.o va_list.o
	$(CC) -ar cr $@ $^

libtcc1.o: lib/libtcc1.c config.h
	$(CC) -c -DTCC_TARGET_X86_64=1 $<

alloca86_64.o: lib/alloca86_64.S
	$(CC) -c $<

va_list.o: lib/va_list.c
	$(CC) -c $<
