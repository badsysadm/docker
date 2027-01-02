# expect: 7 <gcc> <g++> <ar> <as> <ld> <gcc> <-E>
ifeq ($(origin CC),default)
CC := gcc
endif
all:
	@./probe $(CC) $(CXX) $(AR) $(AS) $(LD) $(CPP)
