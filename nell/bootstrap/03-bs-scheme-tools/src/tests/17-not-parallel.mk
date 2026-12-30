# expect: OK
 .NOTPARALLEL:
all: a b
a: ; @sleep 0.3 && touch a
b: ; @test -f a && echo OK
