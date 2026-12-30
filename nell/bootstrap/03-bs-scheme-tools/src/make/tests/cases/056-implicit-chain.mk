# expect: yy\nzz
all: a.zz
%.zz: %.yy ; @echo zz
%.yy: %.xx ; @echo yy
a.xx: ; @true
