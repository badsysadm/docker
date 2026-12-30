# expect: [scoped]
all: X = scoped
all: sub
sub: ; @echo [$(X)]
