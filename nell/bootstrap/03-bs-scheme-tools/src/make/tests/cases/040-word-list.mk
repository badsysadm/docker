# expect: 2 b c
all: ; @echo $(words a b) $(wordlist 2,3,a b c d)
