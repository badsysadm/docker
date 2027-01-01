# expect: 1 command line m64=../lib install-headers-cp -g0\n2 environment m64=../lib install-headers-cp -g0
MAKEOVERRIDES =
all: ; @$(MAKE) child
child:
	@echo $(MAKELEVEL) $(origin MULTILIB_OSDIRNAMES) $(MULTILIB_OSDIRNAMES) $(INSTALL_HEADERS_DIR) $(LIBGCC2_DEBUG_CFLAGS)
	@$(MAKE) grandchild
grandchild:
	@echo $(MAKELEVEL) $(origin MULTILIB_OSDIRNAMES) "$$MULTILIB_OSDIRNAMES" "$$INSTALL_HEADERS_DIR" "$$LIBGCC2_DEBUG_CFLAGS"
