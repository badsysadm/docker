# expect: 3
all: ; @echo $(file >list,a)$(file >>list,b)$(file >>list,c)$(words $(file <list))
