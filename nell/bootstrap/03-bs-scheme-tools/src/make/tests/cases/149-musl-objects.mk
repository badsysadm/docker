# expect: 4 <-ar> <rc> <libc.a> <@objects>\n2 <a.o> <b.o>
all: libc.a
libc.a: a.o b.o a.o | headers
	$(file >objects,$^)
	@./probe -ar rc $@ @objects
	@./probe $(file <objects)
a.o b.o headers:
