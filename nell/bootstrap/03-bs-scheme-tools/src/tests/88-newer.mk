# expect: a b
all: a b a
	@echo $?
a b: ; @true
