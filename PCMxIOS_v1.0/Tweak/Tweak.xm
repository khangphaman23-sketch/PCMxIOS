#import <UIKit/UIKit.h>
#import "PCMOverlay.h"

static NSString * const kPCMTargetBundle = @"com.example.targetapp";
static __weak PCMOverlay *gPCMOverlay = nil;

%group PCMxIOSHooks

%hook UIViewController

- (void)viewDidAppear:(BOOL)animated {
    %orig;

    NSString *bundleID = NSBundle.mainBundle.bundleIdentifier;
    if (![bundleID isEqualToString:kPCMTargetBundle]) {
        return;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *window = self.view.window;
        if (!window || gPCMOverlay) {
            return;
        }

        PCMOverlay *overlay = [[PCMOverlay alloc] initWithHostWindow:window];
        gPCMOverlay = overlay;
        [overlay show];
    });
}

%end
%end

%ctor {
    @autoreleasepool {
        NSString *bundleID = NSBundle.mainBundle.bundleIdentifier;
        if ([bundleID isEqualToString:kPCMTargetBundle]) {
            %init(PCMxIOSHooks);
        }
    }
}
