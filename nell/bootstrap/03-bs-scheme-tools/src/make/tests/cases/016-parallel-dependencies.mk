# expect: OK
all: a b | c
	@test -f a && test -f b && test -f c && echo OK
a b c: ; @touch $@
