# expect: custom\ntab
.RECIPEPREFIX = >
first:
>@echo custom
.RECIPEPREFIX =
all: first
	@echo tab
