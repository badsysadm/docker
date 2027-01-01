CC := tcc-bootstrap
CFLAGS := -static -DTCC_TARGET_X86_64=1 -DONE_SOURCE=1 -DCONFIG_TCC_STATIC=1 \
    -DCONFIG_USE_LIBGCC=1 '-DTCC_VERSION="$(VERSION)"' \
    '-DCONFIG_TCCDIR="/usr/lib/mes/tcc"' '-DCONFIG_TCC_CRTPREFIX="/usr/lib/mes"' \
    '-DCONFIG_TCC_ELFINTERP="/mes/loader"' '-DCONFIG_TCC_LIBPATHS="/usr/lib/mes:/usr/lib/mes/tcc"' \
    '-DCONFIG_TCC_SYSINCLUDEPATHS="/usr/include/mes"' '-DTCC_LIBGCC="/usr/lib/mes/libc.a"'

.PHONY: /usr/bin/tcc
/usr/bin/tcc: tcc.c config.h
	mkdir -p /tmp
	$(CC) $(CFLAGS) -o $@ $<

config.h:
	catm $@
