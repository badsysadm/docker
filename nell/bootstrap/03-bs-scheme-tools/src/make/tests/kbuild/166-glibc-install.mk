# expect: lib/plain.so lib/libm.so lib/libm.so.6
install-lib := libm_pic.a plain.so libm.a
libm.so-version := .6
shared := $(filter %.so,$(install-lib:%_pic.a=%.so))
versioned := $(strip $(foreach so,$(shared),$(patsubst %,$(so),$($(so)-version))))
plain := $(filter-out $(versioned),$(shared))
all: $(plain:%=lib/%) $(foreach L,$(versioned),lib/$L lib/$L$($L-version))
	@echo $^
$(plain:%=lib/%): lib/%.so: obj/%.so
	@test "$<" = obj/plain.so
obj/plain.so lib/libm.so lib/libm.so.6: ;
