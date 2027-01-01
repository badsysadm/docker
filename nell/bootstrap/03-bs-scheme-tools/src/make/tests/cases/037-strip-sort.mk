# expect: a b a b
all: ; @echo $(strip   a  b ) $(sort b a a)
