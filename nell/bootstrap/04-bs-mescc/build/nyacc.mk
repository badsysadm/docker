GRAMMARS := c99 c99cx c99x cpp
TABLES := $(addprefix module/nyacc/lang/c99/mach.d/,$(GRAMMARS))
MES_ARENA := 20000000
export MES_ARENA

.PHONY: all clean cpp c99
all: c99
	mes-m2 -L module gen-c99cx-files.scm

c99: MES_ARENA := 32000000
c99: cpp
	mes-m2 -L module gen-c99-files.scm

cpp: clean
	mkdir -p /tmp
	mes-m2 -L module gen-cpp-files.scm

clean:
	rm $(addsuffix -act.scm,$(TABLES)) $(addsuffix -tab.scm,$(TABLES))
