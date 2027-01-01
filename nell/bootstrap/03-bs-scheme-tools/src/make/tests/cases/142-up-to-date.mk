# expect: built\n1 <ready>\n1 <ready>
all: result
	@./probe ready
result:
	@./probe build
