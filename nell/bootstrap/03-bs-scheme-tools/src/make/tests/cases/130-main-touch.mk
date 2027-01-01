# expect: item 1
LIST += item
ifeq ($(MAKE_RESTARTS),)
Makefile: force
	@sleep 1 && touch $@
.PHONY: force
endif
all: ; @echo $(LIST) $(MAKE_RESTARTS)
