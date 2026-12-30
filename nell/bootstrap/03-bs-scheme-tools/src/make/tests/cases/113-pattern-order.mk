# expect: specific
ab%.o: X=specific
%.o: X=base
all: abc.o
abc.o: ; @echo $(X)
