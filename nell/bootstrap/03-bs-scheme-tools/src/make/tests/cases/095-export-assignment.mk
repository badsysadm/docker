# expect: a b new
export A:=a
export B = $(X)
X = b
NELLTEST = new
all: ; @echo $$A $$B $$NELLTEST
