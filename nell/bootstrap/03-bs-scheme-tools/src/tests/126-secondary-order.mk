# expect: order~c~c a~c a~z x\nc:c a b:c a b:z x y
.SECONDEXPANSION:
all: a | x
all: b | $$(info order~$$<~$$^~$$+~$$|) y
all: c | z
	@echo '$<:$^:$+:$|'
a b c x y z: ; @true
