# expect: first/a.c second/b.c third/c.c common/d.h local.c
setup := $(shell mkdir first second third common && touch first/a.c second/a.c second/b.c third/c.c common/d.h common/a.c first/local.c local.c)
VPATH = common
vpath %.c first:second
vpath %.c third
all: a.c b.c c.c d.h local.c
	@echo $^
