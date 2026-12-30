# expect: OK
all: a .WAIT b
a: ; @sleep 0.3 && touch a
b: ; @test -f a && echo OK
