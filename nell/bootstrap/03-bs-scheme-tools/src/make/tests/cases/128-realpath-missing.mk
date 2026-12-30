# expect: Makefile
setup := $(shell ln -s missing broken && ln -s loop loop)
all:
	@echo $(notdir $(realpath missing broken loop ./Makefile))
