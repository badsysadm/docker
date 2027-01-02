# expect: -cos-static libm-test-cos.inc auto-libm-test-out-cos
all: obj/libm-test-cos-static.c
.SECONDEXPANSION:
obj/libm-test-cos-static.c: obj/libm-test%.c: libm-test$$(subst -static,,%).inc \
                                            auto-libm-test-out$$(subst -static,,%)
	@echo $* $^
libm-test-cos.inc auto-libm-test-out-cos: ;
