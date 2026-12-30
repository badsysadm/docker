# expect: recipe~a~a b~a a b~x\nmiddle~d~d a b~d a a b~x\nd:d a b c:d a a b c:x y
.SECONDEXPANSION:
all: a a b | x
all: $$(info middle~$$<~$$^~$$+~$$|) c | y
all: $$(info recipe~$$<~$$^~$$+~$$|) d
	@echo '$<:$^:$+:$|'
a b c d x y: ; @true
