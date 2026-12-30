# expect: data/file data/file data/file data
setup := $(shell mkdir data && touch data/file && ln -s data dir && ln -s dir/file first && ln -s ../first data/chain && ln -s $(CURDIR)/first absolute)
all:
	@echo $(patsubst $(CURDIR)/%,%,$(realpath dir/file data/chain absolute dir))
