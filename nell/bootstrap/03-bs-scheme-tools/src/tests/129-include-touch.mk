# expect: ok 1
ifeq ($(MAKE_RESTARTS),)
setup := $(shell echo X=ok > part.mk)
part.mk: force
	@sleep 1 && touch $@
.PHONY: force
endif
include part.mk
all: ; @echo $(X) $(MAKE_RESTARTS)
