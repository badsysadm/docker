HOSTCC := tcc-0.9.26
LIBS := lib/libc.a lib/crt1.o lib/crti.o lib/crtn.o

.PHONY: all
all: /tmp/headers
	cp /usr/include/mes/stdarg.h include/stdarg.h
	patch -s -F0 -Np1 -i /src/patches/_build.patch
	mkdir -p obj/include/bits obj/src/internal
	/tmp/headers
	rm include/alltypes.h.in
	cp /src/version.h obj/src/internal/version.h
	$(MAKE) -j1 ARCH=x86_64 CC=tcc 'AR=tcc -ar' CFLAGS_AUTO= $(LIBS)

/tmp/headers: /src/headers.c
	$(HOSTCC) -static $< -o $@
