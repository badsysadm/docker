# expect: 7 <cc> <-O2> <-DTEST> <-m64> <-c> <-o> <all>\n7 <cc> <-g> <-DTEST> <-march=x86-64> <-c> <-o> <all>
CFLAGS = -O2
ASFLAGS = -g
CPPFLAGS = -DTEST
TARGET_ARCH = -m64
TARGET_MACH = -march=x86-64
all:
	@./probe $(COMPILE.c) $(OUTPUT_OPTION)
	@./probe $(COMPILE.S) $(OUTPUT_OPTION)
