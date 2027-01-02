# expect: 4 <file> <custom> <-shared> <all>
LINK.o = custom $(flags)
flags := -shared
all:
	@./probe $(origin LINK.o) $(LINK.o) $@
