# expect: 1 <first>\n1 <second>
.ONESHELL:
all:
	@./probe first
	@./probe second
