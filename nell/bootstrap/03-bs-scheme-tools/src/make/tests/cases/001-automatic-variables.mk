# expect: all a a b
all: a b a
	@echo $@ $< $^
a b: ; @true
