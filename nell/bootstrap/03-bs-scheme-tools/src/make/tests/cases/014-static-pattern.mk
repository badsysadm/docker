# expect: a a.c
all: a.o
a.o: %.o: %.c ; @echo $* $<
a.c: ; @true
