// PRO - ban thu 1: nut noi + tu bam mot diem (TrollStore Lite)
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <spawn.h>
#import <mach/mach_time.h>
#import <mach-o/dyld.h>

#define STOP_NOTE CFSTR("com.pcm.pro.stop")
#define SYM(name) dlsym(RTLD_DEFAULT, name)

extern char **environ;

@interface UIApplication (Private)
- (void)__completeAndRunAsPlugin;
- (void)_accessibilityInit;
- (void)_enqueueHIDEvent:(void *)event;
@end

@interface UIWindow (Private)
- (unsigned int)_contextId;
@end

@protocol ProHosting
- (void)registerWindowWithContextID:(unsigned int)contextID atLevel:(double)level;
@end

static void LoadPrivateFrameworks(void) {
    dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW);
    dlopen("/System/Library/PrivateFrameworks/GraphicsServices.framework/GraphicsServices", RTLD_NOW);
    dlopen("/System/Library/PrivateFrameworks/BackBoardServices.framework/BackBoardServices", RTLD_NOW);
    dlopen("/System/Library/PrivateFrameworks/SpringBoardServices.framework/SpringBoardServices", RTLD_NOW);
}

#pragma mark - Gia lap cham man hinh

// x, y: toa do theo man hinh DOC, tu 0 den 1
static void SendTouch(double x, double y, BOOL down) {
    typedef void *(*CreateClient)(CFAllocatorRef);
    typedef void *(*CreateHand)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t, uint32_t, uint32_t,
                                double, double, double, double, double, Boolean, Boolean, uint32_t);
    typedef void *(*CreateFinger)(CFAllocatorRef, uint64_t, uint32_t, uint32_t, uint32_t,
                                  double, double, double, double, double, Boolean, Boolean, uint32_t);
    typedef void (*SetInt)(void *, uint32_t, long);
    typedef void (*Append)(void *, void *, uint32_t);
    typedef void (*SetSender)(void *, uint64_t);
    typedef void (*Dispatch)(void *, void *);

    static void *client;
    if (!client) client = ((CreateClient)SYM("IOHIDEventSystemClientCreate"))(kCFAllocatorDefault);

    uint64_t now = mach_absolute_time();
    uint32_t mask = 1 | 2; // range | touch

    void *hand = ((CreateHand)SYM("IOHIDEventCreateDigitizerEvent"))(
        kCFAllocatorDefault, now, 3, 0, 0, mask, 0, 0, 0, 0, 0, 0, down, down, 0);
    ((SetInt)SYM("IOHIDEventSetIntegerValue"))(hand, 0xB0019, 1); // gan voi man hinh

    void *finger = ((CreateFinger)SYM("IOHIDEventCreateDigitizerFingerEvent"))(
        kCFAllocatorDefault, now, 1, 2, mask, x, y, 0, 0, 0, down, down, 0);
    ((SetInt)SYM("IOHIDEventSetIntegerValue"))(hand, 0x4, 1); // cam ung co san cua may
    typedef void (*SetFloat)(void *, uint32_t, double);
    ((SetFloat)SYM("IOHIDEventSetFloatValue"))(finger, 0xB0014, 0.04); // do rong dau ngon tay
    ((SetFloat)SYM("IOHIDEventSetFloatValue"))(finger, 0xB0015, 0.04);
    ((Append)SYM("IOHIDEventAppendEvent"))(hand, finger, 0);
    ((SetSender)SYM("IOHIDEventSetSenderID"))(hand, 0x8000000817319375ULL);
    ((Dispatch)SYM("IOHIDEventSystemClientDispatchEvent"))(client, hand);

    CFRelease(finger);
    CFRelease(hand);
}

#pragma mark - Cua so noi

@interface ProWindow : UIWindow
@end

@implementation ProWindow
+ (BOOL)_isSystemWindow { return YES; }
- (BOOL)_isWindowServerHostingManaged { return NO; }
- (BOOL)_isSecure { return YES; }
- (BOOL)_shouldCreateContextAsSecure { return YES; }
@end

static ProWindow *MakeCircle(CGPoint center, CGFloat size, NSString *title, UIColor *color) {
    ProWindow *window = [[ProWindow alloc] initWithFrame:CGRectMake(0, 0, size, size)];
    window.center = center;
    window.windowLevel = 10000010.0;
    window.rootViewController = [UIViewController new];

    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, size, size)];
    label.text = title;
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont boldSystemFontOfSize:15];
    label.textColor = UIColor.whiteColor;
    label.backgroundColor = color;
    label.layer.cornerRadius = size / 2;
    label.layer.masksToBounds = YES;
    label.userInteractionEnabled = YES;
    label.transform = CGAffineTransformMakeRotation(M_PI_2); // chu dung khi choi ngang
    [window.rootViewController.view addSubview:label];
    return window;
}

@interface HudDelegate : NSObject <UIApplicationDelegate>
@property (nonatomic, strong) ProWindow *button;
@property (nonatomic, strong) ProWindow *target;
@property (nonatomic, assign) BOOL busy;
@end

@implementation HudDelegate

- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    CGSize screen = UIScreen.mainScreen.bounds.size;

    self.button = MakeCircle(CGPointMake(screen.width - 50, 120), 56, @"PRO",
                             [UIColor colorWithRed:0.1 green:0.5 blue:1 alpha:0.9]);
    self.target = MakeCircle(CGPointMake(screen.width / 2, screen.height / 2), 44, @"+",
                             [UIColor colorWithRed:1 green:0.2 blue:0.2 alpha:0.7]);

    for (ProWindow *window in @[self.button, self.target]) {
        window.hidden = NO;
        UIView *view = window.rootViewController.view;
        [view addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
        id<ProHosting> host = [NSClassFromString(@"SBSAccessibilityWindowHostingController") new];
        [host registerWindowWithContextID:[window _contextId] atLevel:window.windowLevel];
    }
    [self.button.rootViewController.view addGestureRecognizer:
        [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(fire)]];
    return YES;
}

- (void)drag:(UIPanGestureRecognizer *)gesture {
    UIWindow *window = gesture.view.window;
    CGPoint p = [gesture locationInView:gesture.view];
    window.center = CGPointMake(window.frame.origin.x + p.x, window.frame.origin.y + p.y);
}

static void After(double seconds, dispatch_block_t block) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), block);
}

- (void)fire {
    if (self.busy) return;
    self.busy = YES;

    // bao hieu da nhan cu bam: nut doi mau xanh la 1 giay
    UIView *label = self.button.rootViewController.view.subviews.firstObject;
    UIColor *old = label.backgroundColor;
    label.backgroundColor = UIColor.systemGreenColor;
    After(1.0, ^{ label.backgroundColor = old; });

    CGSize screen = UIScreen.mainScreen.bounds.size;
    double x = self.target.center.x / screen.width;
    double y = self.target.center.y / screen.height;

    self.target.hidden = YES; // an dau + de cu cham xuyen xuong game
    After(0.15, ^{ SendTouch(x, y, YES); });
    After(0.23, ^{ SendTouch(x, y, NO); });
    After(0.80, ^{ self.target.hidden = NO; self.busy = NO; });
}

@end

static void HandleHID(void *target, void *refcon, void *service, void *event) {
    [UIApplication.sharedApplication _enqueueHIDEvent:event];
}

static void StopHud(CFNotificationCenterRef c, void *o, CFNotificationName n, const void *obj, CFDictionaryRef info) {
    exit(0);
}

static int RunHud(void) {
    LoadPrivateFrameworks();
    [UIScreen initialize];
    CFRunLoopGetCurrent();

    ((void (*)(void))SYM("GSInitialize"))();
    ((void (*)(void))SYM("BKSDisplayServicesStart"))();
    ((void (*)(void))SYM("UIApplicationInitialize"))();
    ((void (*)(Class))SYM("UIApplicationInstantiateSingleton"))([UIApplication class]);

    static HudDelegate *delegate;
    delegate = [HudDelegate new];
    UIApplication.sharedApplication.delegate = delegate;
    [UIApplication.sharedApplication _accessibilityInit];

    [NSRunLoop currentRunLoop];
    ((void (*)(void *))SYM("BKSHIDEventRegisterEventCallback"))((void *)HandleHID);
    ((void (*)(int))SYM("GSEventInitialize"))(0);
    ((void (*)(CFStringRef))SYM("GSEventPushRunLoopMode"))(kCFRunLoopDefaultMode);

    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, StopHud,
                                    STOP_NOTE, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);

    [UIApplication.sharedApplication __completeAndRunAsPlugin];
    CFRunLoopRun();
    return 0;
}

#pragma mark - App chinh

static void PostStop(void) {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), STOP_NOTE, NULL, NULL, YES);
}

// Chay lai chinh app nay voi quyen root, che do -hud
static int SpawnHud(void) {
    typedef int (*SetPersona)(posix_spawnattr_t *, uid_t, uint32_t);
    typedef int (*SetId)(posix_spawnattr_t *, uid_t);

    posix_spawnattr_t attr;
    posix_spawnattr_init(&attr);
    ((SetPersona)SYM("posix_spawnattr_set_persona_np"))(&attr, 99, 1);
    ((SetId)SYM("posix_spawnattr_set_persona_uid_np"))(&attr, 0);
    ((SetId)SYM("posix_spawnattr_set_persona_gid_np"))(&attr, 0);

    char path[1024];
    uint32_t size = sizeof(path);
    _NSGetExecutablePath(path, &size);
    char *args[] = { path, "-hud", NULL };

    pid_t pid;
    int result = posix_spawn(&pid, path, NULL, &attr, args, environ);
    posix_spawnattr_destroy(&attr);
    return result; // 0 la thanh cong
}

@interface MainController : UIViewController
@property (nonatomic, strong) UILabel *status;
@end

@implementation MainController

- (UIButton *)button:(NSString *)title y:(CGFloat)y action:(SEL)action {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.frame = CGRectMake(40, y, self.view.bounds.size.width - 80, 56);
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont boldSystemFontOfSize:22];
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    return button;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    [self button:@"BẬT nút PRO" y:200 action:@selector(start)];
    [self button:@"TẮT nút PRO" y:280 action:@selector(stop)];

    self.status = [[UILabel alloc] initWithFrame:CGRectMake(20, 360, self.view.bounds.size.width - 40, 80)];
    self.status.textAlignment = NSTextAlignmentCenter;
    self.status.numberOfLines = 0;
    [self.view addSubview:self.status];
}

- (void)start {
    PostStop(); // tat ban cu neu dang chay
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        int result = SpawnHud();
        self.status.text = result == 0 ? @"Đã bật" : [NSString stringWithFormat:@"Lỗi bật: %d", result];
    });
}

- (void)stop {
    PostStop();
    self.status.text = @"Đã tắt";
}

@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [MainController new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        if (argc > 1 && strcmp(argv[1], "-hud") == 0) return RunHud();
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
