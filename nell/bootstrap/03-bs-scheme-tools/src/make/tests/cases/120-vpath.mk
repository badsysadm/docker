# expect: src/a.c src/a.c inc/b.h
setup := $(shell mkdir src inc && touch src/a.c inc/b.h)
VPATH = missing:src inc
all: a.c b.h
	@echo $< $^
