# expect: a b c
F=$(if $(1),$(firstword $(1)) $(call $0,$(wordlist 2,9,$(1))))
all: ; @echo $(call F,a b c)
