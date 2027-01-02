# expect: child
define iterator
all: FORCE ; \
	+@$$(MAKE) --no-print-directory child
endef
$(iterator)
FORCE:
child:
	@echo child
