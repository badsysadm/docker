# expect: forced
override NELLCLI = forced
NELLCLI = ignored
all: ; @echo $(NELLCLI)
