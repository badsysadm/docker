# expect: a.o b.o .dir
.SECONDEXPANSION:
all: $$(addsuffix .o,$$(files)) | $$(@D)dir
	@echo $^ $|
files=a b
a.o b.o .dir: ; @true
