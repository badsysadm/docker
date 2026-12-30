# expect: compile -O2 lib -lm\nlink build/genautomata.o lib -lm\noutside lib
BUILD_LIBS = lib
BUILD_COMPILERFLAGS = -O2
export BUILD_LIBS
all: build/genautomata
	@echo outside "$$BUILD_LIBS"
build/genautomata: BUILD_LIBS += -lm
build/genautomata: build/genautomata.o
	@echo link $(filter-out $(BUILD_LIBDEPS),$^) $(BUILD_LIBS)
build/%.o:
	@echo compile $(BUILD_COMPILERFLAGS) "$$BUILD_LIBS"
