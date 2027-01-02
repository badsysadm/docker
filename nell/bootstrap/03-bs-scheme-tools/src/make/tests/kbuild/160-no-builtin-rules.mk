# expect: r default cc\nr default cc
all:
	@$(MAKE) --no-print-directory -r -C . inner.o
inner.o:
	@echo $(firstword $(MAKEFLAGS)) $(origin LINK.o) $(strip $(LINK.o))$*
	@$(MAKE) --no-print-directory -C . nested.o
nested.o:
	@echo $(firstword $(MAKEFLAGS)) $(origin LINK.o) $(strip $(LINK.o))$*
