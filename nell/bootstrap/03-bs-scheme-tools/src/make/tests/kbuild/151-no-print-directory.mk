# expect: --no-print-directory\n--no-print-directory
seen := $(filter --no-print-directory,$(MAKEFLAGS))
all:
	@$(MAKE) --no-print-directory -C . child
child:
	@echo $(seen)
	@$(MAKE) -C . nested
nested:
	@echo $(filter --no-print-directory,$(MAKEFLAGS))
