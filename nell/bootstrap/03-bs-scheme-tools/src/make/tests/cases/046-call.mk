# expect: a-b
F = $(1)-$(2)
all: ; @echo $(call F,a,b)
