# expect: yes
ifeq "a" "a"
X=yes
endif
all: ; @echo $(X)
