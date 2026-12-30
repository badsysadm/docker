# expect: [1]
X := $(shell false)
all: ; @echo [$(.SHELLSTATUS)]
