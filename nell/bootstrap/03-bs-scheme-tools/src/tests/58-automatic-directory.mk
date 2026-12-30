# expect: x y|a b
all: x/a y/b
	@echo '$(^D)|$(^F)'
x/a y/b: ; @true
