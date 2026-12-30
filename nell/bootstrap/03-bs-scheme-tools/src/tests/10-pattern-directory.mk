# expect: obj/src/a.c
all: obj/a.o
%.o: src/%.c ; @echo $<
obj/src/a.c: ; @true
