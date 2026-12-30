# expect: prep\nobj/a.o obj/b.o\n-I/usr/include /usr/lib/crt1.o -o tcc tcc.c
X := $(addprefix obj/,$(addsuffix .o,$(basename a.c b.c)))
all: | prep
	@/bin/echo $(X)
	@/bin/echo -I/usr/include \
	    /usr/lib/crt1.o -o tcc tc\
	c.c
prep:
	@/bin/echo prep
