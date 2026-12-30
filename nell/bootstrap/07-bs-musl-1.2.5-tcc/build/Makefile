HOSTCC := tcc-bootstrap
CFLAGS := -std=c99 -ffreestanding -nostdinc -D_XOPEN_SOURCE=700 -I./arch/x86_64 \
    -I./arch/generic -Iobj/src/internal -I./src/include -I./src/internal -Iobj/include -I./include

# Оставляем переносимые реализации математики, fenv и memset.
FILES := $(filter-out src/complex/% src/math/x86_64/% src/fenv/x86_64/% \
    src/string/x86_64/memset.s,$(file </src/sources))
ARCH := $(foreach f,$(FILES),$(if $(filter %/x86_64/,$(dir $(f))),$(f)))
REPLACED := $(addsuffix .c,$(subst /x86_64/,/,$(basename $(ARCH))))
SOURCES := $(filter-out $(REPLACED),$(FILES))
OBJECTS := $(addprefix obj/,$(addsuffix .o,$(basename $(SOURCES))))

ifeq ($(strip $(OBJECTS)),)
$(error Нет исходников musl)
endif

.PHONY: all headers
all: lib/libc.a lib/crt1.o lib/crti.o lib/crtn.o

headers: /tmp/headers $(dir $(OBJECTS))
	cp /usr/include/mes/stdarg.h include/stdarg.h
	mkdir -p lib obj/include/bits obj/src/internal
	/tmp/headers
	rm include/alltypes.h.in
	cp /src/version.h obj/src/internal/version.h

/tmp/headers: /src/headers.c
	mkdir -p /tmp
	$(HOSTCC) -static $< -o $@

$(OBJECTS) lib/crt1.o lib/crti.o lib/crtn.o: | headers

obj/%/:
	mkdir -p $@

obj/%.o: %.c
	tcc $(CFLAGS) -c -o $@ $<

obj/%.o: %.s
	tcc $(CFLAGS) -c -o $@ $<

obj/%.o: %.S
	tcc $(CFLAGS) -c -o $@ $<

lib/libc.a: $(OBJECTS)
	$(file >/src/objects,$^)
	tcc -ar rc $@ @/src/objects

lib/crt1.o: crt/crt1.c
	tcc $(CFLAGS) -DCRT -c -o $@ $<

lib/crti.o lib/crtn.o: lib/%.o: crt/x86_64/%.s
	tcc $(CFLAGS) -DCRT -c -o $@ $<
