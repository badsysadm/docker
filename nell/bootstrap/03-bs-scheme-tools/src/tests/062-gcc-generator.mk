# expect: dep base -lm\ntarget base -lm\n-DIN_GCC_FRONTEND -DIN_GCC_FRONTEND base
ALL_HOST_FRONTEND_OBJS = a.o b.o
$(foreach file,$(ALL_HOST_FRONTEND_OBJS),$(eval CFLAGS-$(file) += -DIN_GCC_FRONTEND))
BUILD_LIBS = base
build/genautomata$(build_exeext) : BUILD_LIBS += -lm
all: build/genautomata
	@echo $(CFLAGS-a.o) $(CFLAGS-b.o) $(BUILD_LIBS)
build/genautomata: dep
	@echo target $(BUILD_LIBS)
dep:
	@echo dep $(BUILD_LIBS)
