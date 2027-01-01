# expect: keep/a.c common/b.h
setup := $(shell mkdir old keep common && touch old/a.c keep/a.c old/b.h keep/b.h common/b.h)
VPATH = common
vpath %.c old
vpath
vpath %.c keep
vpath %.h keep
vpath %.h
all: a.c b.h
	@echo $^
