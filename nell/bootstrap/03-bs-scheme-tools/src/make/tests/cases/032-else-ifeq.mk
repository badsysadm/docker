# expect: C
ifeq (a,b)
X=A
else ifeq (b,c)
X=B
else
X=C
endif
all: ; @echo $(X)
