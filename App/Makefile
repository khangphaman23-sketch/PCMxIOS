TARGET = iphone:clang:latest:13.0
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = PCMxIOS
PCMxIOS_FILES = PCMxIOSApp/main.m PCMxIOSApp/AppDelegate.m PCMxIOSApp/HomeViewController.m
PCMxIOS_FRAMEWORKS = UIKit Foundation
PCMxIOS_CFLAGS = -fobjc-arc
PCMxIOS_INFOPLIST = PCMxIOSApp/Info.plist
PCMxIOS_RESOURCE_FILES = PCMxIOSApp/AppIcon@2x.png PCMxIOSApp/AppIcon@3x.png

include $(THEOS_MAKE_PATH)/application.mk
