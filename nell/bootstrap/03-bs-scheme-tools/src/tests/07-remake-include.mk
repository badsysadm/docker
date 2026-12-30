# expect: yes
include auto.mk
all: ; @echo $(X)
auto.mk: ; @echo X=yes > auto.mk
