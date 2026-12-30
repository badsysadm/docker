# expect: 2
all: ; @echo $(file >x,a)$(file >>x,b)$(words $(file <x))
