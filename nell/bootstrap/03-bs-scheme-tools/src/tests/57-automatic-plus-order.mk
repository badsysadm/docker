# expect: a b a|c
all: a b a | c
	@echo '$+|$|'
a b c: ; @true
