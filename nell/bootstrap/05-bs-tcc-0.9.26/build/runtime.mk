CFLAGS := -c -D HAVE_CONFIG_H=1 -I include -I include/linux/x86_64
LIB := /usr/lib/mes

.PHONY: initial startup runtime unified-libc.o libtcc1.o
initial: startup runtime

startup:
	mkdir -p $(LIB)/tcc
	$(CC) $(CFLAGS) -o $(LIB)/crt1.o lib/linux/x86_64-mes-gcc/crt1.c
	catm $(LIB)/crtn.o
	catm $(LIB)/crti.o
	$(CC) -c -D TCC_TARGET_X86_64=1 -o va.o ../tcc/lib/va_list.c

runtime: unified-libc.o libtcc1.o
	$(CC) -ar cr $(LIB)/libc.a unified-libc.o
	$(CC) -ar cr $(LIB)/tcc/libtcc1.a libtcc1.o va.o

unified-libc.o: unified-libc.c
	$(CC) $(CFLAGS) -o $@ $<

libtcc1.o: lib/libtcc1.c
	$(CC) $(CFLAGS) -o $@ -D HAVE_LONG_LONG=1 -D HAVE_FLOAT=1 $<
