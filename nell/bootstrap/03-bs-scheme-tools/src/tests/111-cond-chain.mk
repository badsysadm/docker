# expect: yes
ifeq (a,a)
X=yes
else ifeq (b,b)
X=bad
else
X=bad
endif
all: ; @echo $(X)
