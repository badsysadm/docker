# expect: 4 <default> <recursive> <default> <cc>
LINK.o ?= wrong
all:
	@./probe $(origin LINK.o) $(flavor LINK.o) $(origin CC) $(CC)
