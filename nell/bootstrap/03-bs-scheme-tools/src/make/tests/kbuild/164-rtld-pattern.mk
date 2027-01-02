# expect: csu\nelf
objects := errno check_fds
all: csu/errno csu/check_fds elf/check_fds elf/errno
	@sort calls
	@rm -rf csu elf calls
$(foreach obj,$(objects),%/$(obj)): FORCE
	@echo $* >> calls
	@mkdir -p $* && touch $*/errno $*/check_fds
FORCE:
