# expect: yes ok
all: ; @echo $(or yes,$(error unused)) $(and a,ok)
