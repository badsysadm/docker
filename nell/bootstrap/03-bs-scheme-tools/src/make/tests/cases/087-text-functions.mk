# expect: b b .c x
all: ; @echo $(findstring b,abc) $(word 2,a b) $(suffix x.c) $(firstword x y)
