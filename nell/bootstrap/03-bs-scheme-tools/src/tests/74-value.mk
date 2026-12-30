# expect: $(Y)
X = $(Y)
Y = expanded
all: ; @echo '$(value X)'
