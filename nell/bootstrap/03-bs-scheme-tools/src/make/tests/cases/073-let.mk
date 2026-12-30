# expect: two three-one
all: ; @echo $(let a rest,one two three,$(rest)-$(a))
