# expect: <cc >|<>|<>|<>
STAGE_CC_WRAPPER = cc
GCC_FOR_TARGET=$(STAGE_CC_WRAPPER) $()
empty =
all:
	@echo '<$(GCC_FOR_TARGET)>|<${}>|<$($(empty))>|<$(:a=b)>'
