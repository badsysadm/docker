# expect: 10 <-B/usr/bin/> <-mglibc> <-Wl,-O1> <-m64> <-nostdlib> <-nostartfiles> <-r> <-o> <dl-allobjs.os> <rtld.os>
reloc-link = $(LINK.o) -nostdlib -nostartfiles -r
CC = ./probe -B/usr/bin/ -mglibc
LDFLAGS = -Wl,-O1
TARGET_ARCH = -m64
all: dl-allobjs.os
dl-allobjs.os: rtld.os
	@$(reloc-link) -o $@ $^
rtld.os:
