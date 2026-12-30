# expect: a b
X := a
Y = b
X += $(Y)
Y = c
all: ; @echo $(X)
