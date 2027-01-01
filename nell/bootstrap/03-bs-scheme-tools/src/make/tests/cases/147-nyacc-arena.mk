# expect: 32000000\n32000000\n20000000
MES_ARENA := 20000000
export MES_ARENA
all: c99
	@./probe env MES_ARENA
c99: MES_ARENA := 32000000
c99: cpp
	@./probe env MES_ARENA
cpp:
	@./probe env MES_ARENA
