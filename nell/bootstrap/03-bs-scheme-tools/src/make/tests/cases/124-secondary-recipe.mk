# expect: recipe~a~a b~a b~x\nr:r a b:r a b r r a b:z x y
.SECONDEXPANSION:
all: $$(info recipe~$$<~$$^~$$+~$$|) r | z
	@echo '$<:$^:$+:$|'
all: a b | x
all: $$< $$^ | $$| y
a b r x y z: ; @true
