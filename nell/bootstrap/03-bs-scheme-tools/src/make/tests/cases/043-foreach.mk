# expect: a.o b.o
all: ; @echo $(foreach n,a b,$(n).o)
