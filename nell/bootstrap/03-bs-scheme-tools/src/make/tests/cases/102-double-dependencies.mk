# expect: a b\na b
all: out
	@echo $$(cat calls)
out:: a
	@echo $< >> calls && touch $@
out:: b
	@echo $< >> calls && touch $@
a b: ; @touch $@
