CC := tcc-mes
CFLAGS := -D BOOTSTRAP=1 -D HAVE_FLOAT=1 -D HAVE_BITFIELD=1 -D HAVE_LONG_LONG=1 \
    -D HAVE_SETJMP=1 -I . -I /usr/include/mes -D TCC_TARGET_X86_64=1 \
    -D 'CONFIG_TCCDIR="/usr/lib/mes/tcc"' -D 'CONFIG_TCC_CRTPREFIX="/usr/lib/mes"' \
    -D 'CONFIG_TCC_ELFINTERP="/mes/loader"' -D 'CONFIG_TCC_LIBPATHS="/usr/lib/mes:/usr/lib/mes/tcc"' \
    -D 'CONFIG_TCC_SYSINCLUDEPATHS="/usr/include/mes"' -D 'TCC_LIBGCC="/usr/lib/mes/libc.a"' \
    -D 'TCC_LIBTCC1="libtcc1.a"' -D CONFIG_TCCBOOT=1 -D CONFIG_TCC_STATIC=1 \
    -D CONFIG_USE_LIBGCC=1 -D 'TCC_VERSION="$(VERSION)"' -D ONE_SOURCE=1

.PHONY: initial relink
initial: tcc.o
	$(CC) -g -static -o /usr/bin/tcc -L . -L /usr/lib/mes $<
	chmod 755 /usr/bin/tcc

tcc.o: tcc.c
	$(CC) -g -v -c -o $@ $(CFLAGS) $<

relink:
	$(CC) -g -static -o /usr/bin/tcc-bootstrap -L . -L /usr/lib/mes tcc.o
	chmod 755 /usr/bin/tcc-bootstrap
	cp /usr/bin/tcc-bootstrap /usr/bin/tcc
	chmod 755 /usr/bin/tcc
