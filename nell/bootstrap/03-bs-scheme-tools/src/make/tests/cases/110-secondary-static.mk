# expect: x.src
.SECONDEXPANSION:
all: x.out
x.out: %.out: $$*.src ; @echo $<
x.src: ; @true
