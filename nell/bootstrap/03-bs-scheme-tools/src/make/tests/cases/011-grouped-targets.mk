# expect: once
all: a b
a b &: ; @echo once
