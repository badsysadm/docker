# expect: []\n[outer]
all: private X = outer
all: sub ; @echo [$(X)]
sub: ; @echo [$(X)]
