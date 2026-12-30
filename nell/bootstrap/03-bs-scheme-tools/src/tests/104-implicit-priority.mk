# expect: direct\ndirect
all: a.o
	@cat $<
%.o: %.c ; @echo chain > $@
%.o: %.s ; @echo direct > $@
%.c: %.in ; @touch $@
a.in a.s: ; @touch $@
