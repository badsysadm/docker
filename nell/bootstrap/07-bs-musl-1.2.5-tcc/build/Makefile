HOSTCC := tcc-0.9.26
CFLAGS := -std=c99 -ffreestanding -nostdinc -D_XOPEN_SOURCE=700 -I./arch/x86_64 \
    -I./arch/generic -Iobj/src/internal -I./src/include -I./src/internal -Iobj/include -I./include

.PHONY: all
all: /tmp/headers
	cp /usr/include/mes/stdarg.h include/stdarg.h
	mkdir -p lib obj/include/bits obj/src/internal
	/tmp/headers
	rm include/alltypes.h.in
	cp /src/version.h obj/src/internal/version.h
	/tools/mes-m2 /src/libc.scm -- $(CFLAGS)
	tcc $(CFLAGS) -DCRT -c -o lib/crt1.o crt/crt1.c
	tcc $(CFLAGS) -DCRT -c -o lib/crti.o crt/x86_64/crti.s
	tcc $(CFLAGS) -DCRT -c -o lib/crtn.o crt/x86_64/crtn.s

/tmp/headers: /src/headers.c
	$(HOSTCC) -static $< -o $@
