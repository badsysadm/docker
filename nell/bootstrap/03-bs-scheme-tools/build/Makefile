PATCHES := /src/patches/setenv-string-buffer-overflow.patch \
    /src/patches/setenv-environ-buffer-overflow.patch \
    /src/patches/rename-file.patch \
    /src/patches/close-loaded-modules.patch \
    /src/patches/gc-stack-bounds.patch \
    /src/patches/unsetenv.patch

.PHONY: all patch

all: patch
	/usr/bin/M2-Planet --debug --architecture amd64 -D __x86_64__=1 -D __linux__=1 -f m2/libc.c -f lib/posix/setenv.c -f m2/mes.c -o /src/mes.M1
	/usr/bin/blood-elf --64 --little-endian -f /src/mes.M1 -o /src/mes.blood-elf-M1
	/usr/bin/M1 --architecture amd64 --little-endian -f lib/m2/x86_64/x86_64_defs.M1 -f lib/x86_64-mes/x86_64.M1 -f lib/linux/x86_64-mes-m2/crt1.M1 -f /src/mes.M1 -f /src/mes.blood-elf-M1 -o /src/mes.hex2
	/usr/bin/rm /tools/mes-m2
	/usr/bin/hex2 --architecture amd64 --little-endian --base-address 0x8048000 -f lib/m2/x86_64/ELF-x86_64.hex2 -f /src/mes.hex2 -o /tools/mes-m2
	/usr/bin/chmod 755 /tools/mes-m2
	/usr/bin/rm /usr/bin/mes-m2 bin/mes-m2 Makefile
	/usr/bin/cp /tools/mes-m2 /usr/bin/mes-m2
	/usr/bin/cp /tools/mes-m2 bin/mes-m2
	/usr/bin/chmod 755 /usr/bin/mes-m2
	/usr/bin/chmod 755 bin/mes-m2

patch:
	/tools/patch $(PATCHES)
