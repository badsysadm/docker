.PHONY: resolve-deps

resolve-deps:
	@REGISTRY=$(call shell_quote,$(REGISTRY)) python3 mk/resolve.py "$(package)"
