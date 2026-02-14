# 低赞过滤
# @cookieodd

ARCHS = arm64 arm64e
TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

LIBRARY_NAME = AWELowLikesFilter

AWELowLikesFilter_FILES = Tweak/Tweak.xm
AWELowLikesFilter_CFLAGS = -fobjc-arc
AWELowLikesFilter_LDFLAGS = -Xlinker -not_for_dyld_shared_cache
AWELowLikesFilter_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/library.mk
