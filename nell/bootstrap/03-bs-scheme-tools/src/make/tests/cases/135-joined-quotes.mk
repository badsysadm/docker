# expect: 2 <-Iinclude> <-DNAME="one two">
all:
	@./probe -I'include' '-DNAME="one two"'
