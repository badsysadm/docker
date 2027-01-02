# expect: left right
define text
left   \
	right
endef
all:
	@echo '$(text)'
