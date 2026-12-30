# expect: a a.xx
all: a.zz
%.zz: %.xx ; @echo $* $<
a.xx: ; @true
