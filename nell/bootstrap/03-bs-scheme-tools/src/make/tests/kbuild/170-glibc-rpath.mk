# expect: /obj:/obj/math:/obj/elf:/obj/nptl:/gcc\n-L/obj -L/obj/math -L/obj/elf -L/obj/nptl -L/gcc\nabcX X
dirs := math elf nptl
rpath = /obj:$(subst $(empty) ,:,$(patsubst ../$(subdir),.,$(dirs:%=/obj/%))):/gcc
all:
	@echo '$(rpath)'
	@echo '-L$(subst :, -L,$(rpath))'
	@echo '$(subst ,X,abc) $(subst ,X,)'
