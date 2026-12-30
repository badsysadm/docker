# expect: 1\n1
all: a b
	@test -f a && test -f b && wc -l < calls
a b &:
	@echo both >> calls && touch a b
