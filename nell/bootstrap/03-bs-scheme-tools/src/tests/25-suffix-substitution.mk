# expect: a.o b.o
S=a.c b.c
all: ; @echo $(S:.c=.o)
