# expect: 10 <-nostdinc> <-I/usr/include> </usr/lib/crt1.o> <-DTCC_VERSION="0.9.27"> <-DCONFIG_TCCDIR="/usr/lib/tcc"> <-o> <tcc> <tcc.c> </usr/lib/libc.a> </usr/lib/libc.a>
VERSION := 0.9.27
CFLAGS := '-DTCC_VERSION="$(VERSION)"' \
    '-DCONFIG_TCCDIR="/usr/lib/tcc"'
CRT := /usr/lib/crt1.o
LIBS := /usr/lib/libc.a /usr/lib/libc.a
all: tcc.c
	@./probe -nostdinc -I/usr/include \
	    $(CRT) $(CFLAGS) -o tcc $< $(LIBS)
tcc.c:
