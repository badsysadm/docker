# expect: a
.SECONDEXPANSION:
X=a
all: $$(X)
	@echo $^
a: ; @true
