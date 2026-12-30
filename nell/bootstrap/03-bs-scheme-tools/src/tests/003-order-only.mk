# expect: x\ny\nx
all: x | y
	@echo $^
x y: ; @echo $@
