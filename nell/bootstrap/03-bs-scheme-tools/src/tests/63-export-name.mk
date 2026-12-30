# expect: [yes]
X = yes
export X
all: ; @echo [$$X]
