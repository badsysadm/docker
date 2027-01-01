MESCC := mes-m2 --no-auto-compile -e main /usr/bin/mescc.scm --
CFLAGS := -I /usr/include/mes -D BOOTSTRAP=1 -D HAVE_LONG_LONG=1 -I tcc \
    -D TCC_TARGET_X86_64=1 -D inline= -D 'CONFIG_TCCDIR="/usr/lib/mes/tcc"' \
    -D 'CONFIG_SYSROOT="/"' -D 'CONFIG_TCC_CRTPREFIX="/usr/lib/mes"' \
    -D 'CONFIG_TCC_ELFINTERP="/mes/loader"' -D 'CONFIG_TCC_SYSINCLUDEPATHS="/usr/include/mes"' \
    -D 'TCC_LIBGCC="/usr/lib/mes/libc.a"' -D CONFIG_TCC_LIBTCC1_MES=0 \
    -D CONFIG_TCCBOOT=1 -D CONFIG_TCC_STATIC=1 -D CONFIG_USE_LIBGCC=1 \
    -D 'TCC_VERSION="$(VERSION)"' -D ONE_SOURCE=1

.PHONY: install
install: tcc-mes
	cp $< /usr/bin/
	chmod 755 /usr/bin/tcc-mes
	catm mes/include/stdarg.h tcc/include/stdarg.h /va.h
	cp mes/include/stdarg.h /usr/include/mes/stdarg.h

tcc-mes: tcc.s
	$(MESCC) --base-address 0x08048000 -o $@ -L /usr/lib $< -nodefaultlibs -l c+tcc -l mescc

tcc.s: tcc/tcc.c mes/include/mes/config.h tcc/config.h
	mkdir -p /tmp
	$(MESCC) -S -o $@ $(CFLAGS) $<

mes/include/mes/config.h tcc/config.h:
	catm $@
