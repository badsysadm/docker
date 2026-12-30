# expect: 1 2\n1 2
all: left right
	@echo $$(wc -l < common.log) $$(wc -l < targets.log)
left right: common | setup
	@test -f setup && echo $@ >> targets.log && touch $@
common:
	@echo built >> common.log && touch $@
setup:
	@touch $@
