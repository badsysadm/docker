# expect: old new
X=old
Y:=$(X)
Z=$(X)
X=new
all: ; @echo $(Y) $(Z)
