# expect: a.o b.c x.c
all: ; @echo $(filter %.o,a.o b.c) $(filter-out %.o,a.o b.c) $(patsubst %.o,%.c,x.o)
