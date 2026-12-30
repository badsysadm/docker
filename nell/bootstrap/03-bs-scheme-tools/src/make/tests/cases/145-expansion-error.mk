# expect: 1 <before>
all: prepare
	@./probe $(error expansion-145)
prepare:
	@./probe before
