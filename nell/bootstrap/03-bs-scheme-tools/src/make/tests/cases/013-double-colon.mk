# expect: first-a\nsecond-b
all:: a ; @echo first-$<
all:: b ; @echo second-$<
a b: ; @true
