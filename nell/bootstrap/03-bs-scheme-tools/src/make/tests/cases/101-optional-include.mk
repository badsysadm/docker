# expect: ready 1\nready 1
-include optional.mk
optional.mk:
	@echo X=ready > $@
	@echo built >> calls
all: ; @echo $(X) $$(wc -l < calls)
