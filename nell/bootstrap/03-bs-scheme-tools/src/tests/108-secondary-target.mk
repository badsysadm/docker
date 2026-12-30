# expect: a b
.SECONDEXPANSION:
all: $$($$@_DEPS)
	@echo $^
all_DEPS = a b
a b: ; @true
