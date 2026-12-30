# expect: kept 7
TEXT := $(shell echo kept; exit 7)
all: ; @echo $(TEXT) $(.SHELLSTATUS)
