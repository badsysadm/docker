# expect: left-a right-b global
X = global
left: X=left
right: X=right
left: a
right: b
a b:
	@echo $(X)-$@ > $@
all: left right
	@echo $$(cat a) $$(cat b) $(X)
