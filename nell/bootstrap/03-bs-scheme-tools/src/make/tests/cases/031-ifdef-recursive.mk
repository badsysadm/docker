# expect: [yes]
X = $(NONE)
ifdef X
Y=yes
endif
all: ; @echo [$(Y)]
