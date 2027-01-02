# expect: 2 <empty> <a>
headers := a b
execstack-default: $(first-word $(headers))
all: execstack-default
	@./probe $(if $(first-word $(headers)),wrong,empty) $(firstword $(headers))
