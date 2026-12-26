ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = PCMxIOS
PCMxIOS_FILES = Tweak.xm PCMOverlay.m
PCMxIOS_CFLAGS = -fobjc-arc
PCMxIOS_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
