# expect: left shared\nleft left\nright right\nglobal
X = global
left: X = left
right: X = right
left right: shared
left right shared:
	@echo $(X) $@
all: left right
	@echo $(X)
