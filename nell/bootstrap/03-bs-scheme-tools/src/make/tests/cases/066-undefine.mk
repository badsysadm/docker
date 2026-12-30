# expect: undefined
X = yes
undefine X
all: ; @echo $(origin X)
