CC := tcc-bootstrap
CFLAGS := -static -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    '-DTCC_VERSION="$(VERSION)"' '-DCONFIG_TCCDIR="/usr/lib/tcc"' \
    '-DCONFIG_TCC_CRTPREFIX="/usr/lib"' '-DCONFIG_TCC_LIBPATHS="/usr/lib:/usr/lib/tcc"' \
    '-DCONFIG_TCC_SYSINCLUDEPATHS="/usr/lib/tcc/include:/usr/include"'

CRT := /usr/lib/crt1.o /usr/lib/crti.o
LIBS := /usr/lib/libc.a /usr/lib/tcc/libtcc1.a /usr/lib/libc.a

.PHONY: /usr/bin/tcc
/usr/bin/tcc: tcc.c config.h /usr/lib/tcc/libtcc1.a
	tcc -nostdinc -nostdlib -I/usr/lib/tcc/include -I/usr/include \
	    $(CRT) $(CFLAGS) -o tcc $< $(LIBS) /usr/lib/crtn.o
	cp tcc $@
	chmod 755 $@

config.h:
	catm $@

/usr/lib/tcc/libtcc1.a: libtcc1.o alloca86_64.o va_list.o
	$(CC) -ar cr $@ $^

libtcc1.o alloca86_64.o va_list.o: | /tmp

/tmp:
	mkdir -p $@

libtcc1.o: lib/libtcc1.c config.h
	$(CC) -c -DTCC_TARGET_X86_64=1 $<

alloca86_64.o: lib/alloca86_64.S
	$(CC) -c $<

va_list.o: lib/va_list.c
	$(CC) -c $<
