# expect: 3 <enabled> <match> <fallback>
flag := yes
ifdef		flag
result := enabled
endif	# flag
ifndef	missing
ifeq	"$(flag)" "yes"
result += match
else	# mismatch
result += wrong
endif	# value
endif	# missing
ifneq	($(flag),yes)
result += wrong
else	ifeq	($(flag),yes)
result += fallback
endif
all:
	@./probe $(result)
