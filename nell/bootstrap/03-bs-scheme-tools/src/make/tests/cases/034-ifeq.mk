# expect: ok
ifeq (1,1)
X=ok
endif
all: ; @echo $(X)
