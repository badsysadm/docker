# expect: 5 <librtld.map> <dl-allobjs.os> <dl-allobjs.os> <libc_pic.a> <stamp>
all: ./librtld.map
./librtld.map: ./dl-allobjs.os ././libc_pic.a libc_pic.a | ./stamp
	@./probe $@ $< $^ $|
./dl-allobjs.os libc_pic.a stamp:
