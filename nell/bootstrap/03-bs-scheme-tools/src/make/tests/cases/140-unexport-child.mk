# expect: unset\nC\nyes\n1 <old>\nunset
unexport NELLTEST
all:
	@./probe env NELLTEST
	@./probe env LC_ALL
	@./probe env NELLCLI
	@./probe $(NELLTEST)
	@./probe env NELLTEST
