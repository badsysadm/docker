# expect: csu\nelf\nelf/ld.so elf/interp.os
subdirs := csu elf
all: elf/ld.so elf/interp.os
	@echo $^
elf/ld.so elf/interp.os: | elf/subdir_lib ;
elf/%: FORCE
	@exit 1
$(foreach t,subdir_lib,$(eval elf/$(t): $(addsuffix /$(t),$(filter-out elf,$(subdirs)))))
$(addsuffix /subdir_lib,$(subdirs)):
	@echo $(@D)
FORCE:
