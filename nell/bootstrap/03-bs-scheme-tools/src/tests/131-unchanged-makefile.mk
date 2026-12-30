# expect: ran 0
ifeq ($(MAKE_RESTARTS),)
Makefile: force
	@echo ran > marker
.PHONY: force
endif
all: ; @echo $$(cat marker) $(if $(MAKE_RESTARTS),$(MAKE_RESTARTS),0)
