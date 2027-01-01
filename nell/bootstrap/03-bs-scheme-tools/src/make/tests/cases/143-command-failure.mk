# expect: 1 <before>
all:
	@./probe before
	@./probe fail
	@./probe unreachable
