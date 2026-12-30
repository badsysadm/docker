# expect: ready 1\nready 1
include generated.mk
generated.mk:
	@echo X=ready > $@
	@echo generated >> calls
all: ; @echo $(X) $$(wc -l < calls)
