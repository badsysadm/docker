# expect: 1 <one\\\n  two>
all:
	@./probe 'one\
	  two'
