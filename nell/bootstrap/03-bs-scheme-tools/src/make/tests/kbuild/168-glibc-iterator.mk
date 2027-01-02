# expect: obj/libm.so -> lib/libm.so.6\nlib/libm.so.6 -> lib/libm.so
all: lib/libm.so
o := libm.so
libm.so-version := .6
define o-iterator-doit
lib/$o: lib/$o$($o-version); $$(make-link)
endef
$(o-iterator-doit)
define o-iterator-doit
lib/$o$($o-version): obj/$o;
	$$(do-install-program)
endef
$(o-iterator-doit)
define do-install-program
@test '$(@F)' = libm.so.6
@echo '$< -> $@'
endef
make-link = @echo '$< -> $@'
obj/libm.so: ;
