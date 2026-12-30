# expect: prep\nobj/a.o obj/b.o
X := $(addprefix obj/,$(addsuffix .o,$(basename a.c b.c)))
all: | prep
	@/bin/echo $(X)
prep:
	@/bin/echo prep
