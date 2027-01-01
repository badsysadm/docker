# expect: b,b
all: ; @echo '$(subst a,b,a,a)'
