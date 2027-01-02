# expect: ax-% bx cx%
.SECONDEXPANSION:
all: x.out
x.out: %.out: $$(info a%-% b% c%%) ; @true
