# expect: x/a a.c a.o b.o x/
all: ; @echo $(basename x/a.c) $(notdir x/a.c) $(addsuffix .o,a b) $(dir x/a.c)
