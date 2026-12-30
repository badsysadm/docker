# expect: [yes]
%.o: X = yes
all: a.o
a.o: ; @echo [$(X)]
