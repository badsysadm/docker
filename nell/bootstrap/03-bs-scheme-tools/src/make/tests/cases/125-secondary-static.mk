# expect: item:item.src:item.src a b:item.src a a b a b:zz
.SECONDEXPANSION:
all: item.out
item.out: a b
item.out: %.out: $$*.src $$< $$^ | zz
	@echo '$*:$<:$^:$+:$|'
item.src a b zz: ; @true
