# expect: ok
define outer
define inner
ok
endef
endef
$(eval $(outer))
all: ; @echo $(inner)
