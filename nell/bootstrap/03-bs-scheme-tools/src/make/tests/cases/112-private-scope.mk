# expect: outer\nlocal\nouter
X=outer
all: item
	@echo $(X)
item: private X=local
item: dep ; @echo $(X)
dep: ; @echo $(X)
