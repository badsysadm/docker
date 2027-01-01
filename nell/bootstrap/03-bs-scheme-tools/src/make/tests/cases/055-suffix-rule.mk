# expect: x x.aa
.SUFFIXES:
.SUFFIXES: .aa .zz
.aa.zz: ; @echo $* $<
all: x.zz
x.aa: ; @true
