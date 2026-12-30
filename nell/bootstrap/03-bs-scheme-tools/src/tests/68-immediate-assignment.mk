# expect: one
X = one
Y :::= $(X)
X = two
all: ; @echo $(Y)
