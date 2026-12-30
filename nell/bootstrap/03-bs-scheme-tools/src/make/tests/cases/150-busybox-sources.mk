# expect: 200 sources
DIGITS := 0 1 2 3 4 5 6 7 8 9
SOURCES := $(foreach h,0 1,$(foreach t,$(DIGITS),$(foreach u,$(DIGITS),libbb/file$(h)$(t)$(u).c)))
all:
	@./probe sources $(SOURCES)
