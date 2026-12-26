#import "PCMOverlay.h"

@interface PCMOverlay ()
@property (nonatomic, weak) UIWindow *hostWindow;
@property (nonatomic, strong) UIButton *bubble;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, assign) BOOL panelVisible;
@end

@implementation PCMOverlay

- (instancetype)initWithHostWindow:(UIWindow *)window {
    self = [super init];
    if (self) {
        _hostWindow = window;
        _panelVisible = NO;
    }
    return self;
}

- (void)show {
    if (!self.hostWindow || self.bubble) return;

    UIButton *bubble = [UIButton buttonWithType:UIButtonTypeSystem];
    bubble.frame = CGRectMake(18, 140, 54, 54);
    bubble.layer.cornerRadius = 27;
    bubble.backgroundColor = [UIColor colorWithRed:0.28 green:0.30 blue:0.95 alpha:0.96];
    [bubble setTitle:@"PCM" forState:UIControlStateNormal];
    [bubble setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    bubble.titleLabel.font = [UIFont boldSystemFontOfSize:13];
    bubble.layer.borderWidth = 1.5;
    bubble.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.8].CGColor;
    [bubble addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];

    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(moveBubble:)];
    [bubble addGestureRecognizer:pan];

    [self.hostWindow addSubview:bubble];
    self.bubble = bubble;
}

- (void)togglePanel {
    if (self.panelVisible) {
        [self.panel removeFromSuperview];
        self.panel = nil;
        self.panelVisible = NO;
        return;
    }

    CGFloat width = MIN(self.hostWindow.bounds.size.width - 32, 340);
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake(16, 210, width, 300)];
    panel.backgroundColor = [UIColor colorWithRed:0.20 green:0.22 blue:0.78 alpha:0.97];
    panel.layer.cornerRadius = 16;
    panel.layer.borderWidth = 1;
    panel.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor;
    panel.clipsToBounds = YES;

    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, width - 70, 30)];
    title.text = @"PCMxIOS  •  MOBILE";
    title.textColor = UIColor.whiteColor;
    title.font = [UIFont boldSystemFontOfSize:17];
    [panel addSubview:title];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(width - 46, 8, 36, 36);
    [close setTitle:@"×" forState:UIControlStateNormal];
    [close setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightLight];
    [close addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];
    [panel addSubview:close];

    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(12, 52, width - 24, 1)];
    line.backgroundColor = [UIColor colorWithWhite:1 alpha:0.25];
    [panel addSubview:line];

    NSArray<NSString *> *items = @[
        @"Mouse Settings",
        @"Key Mapping",
        @"Joystick",
        @"Swipe",
        @"Profiles",
        @"About PCMxIOS"
    ];

    CGFloat y = 68;
    for (NSString *item in items) {
        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(18, y, width - 36, 30)];
        label.text = item;
        label.textColor = UIColor.whiteColor;
        label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
        [panel addSubview:label];

        UIView *separator = [[UIView alloc] initWithFrame:CGRectMake(18, y + 34, width - 36, 1)];
        separator.backgroundColor = [UIColor colorWithWhite:1 alpha:0.14];
        [panel addSubview:separator];
        y += 38;
    }

    [self.hostWindow addSubview:panel];
    self.panel = panel;
    self.panelVisible = YES;
}

- (void)moveBubble:(UIPanGestureRecognizer *)gesture {
    UIView *view = gesture.view;
    CGPoint translation = [gesture translationInView:self.hostWindow];
    view.center = CGPointMake(view.center.x + translation.x, view.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:self.hostWindow];

    CGRect bounds = self.hostWindow.bounds;
    CGFloat halfW = view.bounds.size.width / 2.0;
    CGFloat halfH = view.bounds.size.height / 2.0;
    CGPoint center = view.center;
    center.x = MAX(halfW, MIN(bounds.size.width - halfW, center.x));
    center.y = MAX(halfH, MIN(bounds.size.height - halfH, center.y));
    view.center = center;
}

@end
