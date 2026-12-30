# expect: a.a:x.o
all: a.a(x.o)
a.a(x.o): ; @echo "$@:$%"
