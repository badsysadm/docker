# expect: second
first: ; @echo first
.DEFAULT_GOAL :=
second: ; @echo $(.DEFAULT_GOAL)
