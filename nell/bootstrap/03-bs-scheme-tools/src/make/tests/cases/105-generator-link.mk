# expect: compile -lm\nlink -lm\nOK
BUILD_LIBS =
export BUILD_LIBS
COMPILER_FOR_BUILD = cc
LINKER_FOR_BUILD = cc
all: build/genprobe
	@./build/genprobe && echo OK

genprobe.c:
	@mkdir -p build
	@echo 'extern double cos(double); int main(void) { volatile double x = 0; return cos(x) != 1; }' > $@

build/genprobe.o: genprobe.c
build/%.o:
	@echo compile $$BUILD_LIBS
	@$(COMPILER_FOR_BUILD) -c -o $@ $<

build/genprobe: BUILD_LIBS += -lm
build/genprobe: build/gen%: build/gen%.o
	@echo link $(BUILD_LIBS)
	@$(LINKER_FOR_BUILD) -o $@ $(filter-out $(BUILD_LIBDEPS),$^) $(BUILD_LIBS)
