# expect: OK
all: $(subst ;,,x) ; @echo OK
x: ; @true
