# expect: special x\nspecial x
all: abc-x.o
	@cat $<
%.o: %.c ; @echo generic $* > $@
abc-%.o: %.c ; @echo special $* > $@
abc-x.c x.c: ; @touch $@
