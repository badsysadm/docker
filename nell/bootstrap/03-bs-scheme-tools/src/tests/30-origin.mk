# expect: command line environment undefined
all: ; @echo $(origin NELLCLI) $(origin NELLTEST) $(origin UNDEFTTT)
