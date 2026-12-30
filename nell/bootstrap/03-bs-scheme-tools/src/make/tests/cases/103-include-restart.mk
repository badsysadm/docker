# expect: yes one 1\nyes one
LIST += one
include file.mk
file.mk: seed
	@echo OK=yes > $@
seed: ; @touch $@
all: ; @echo $(OK) $(LIST) $(MAKE_RESTARTS)
