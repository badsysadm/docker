# expect: x.src
.SECONDEXPANSION:
all: x.out
%.out: $$*.src ; @echo $<
x.src: ; @true
