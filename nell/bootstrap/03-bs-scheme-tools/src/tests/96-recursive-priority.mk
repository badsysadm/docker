# expect: 1 command line m64=../lib install-headers-cp -g0\n2 command line m64=../lib install-headers-cp -g0
all: ; @$(MAKE) child
child: show
	@$(MAKE) show
show:
	@echo $(MAKELEVEL) $(origin MULTILIB_OSDIRNAMES) "$$MULTILIB_OSDIRNAMES" "$$INSTALL_HEADERS_DIR" "$$LIBGCC2_DEBUG_CFLAGS"
