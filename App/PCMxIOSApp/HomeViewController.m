#import "HomeViewController.h"
#import <QuartzCore/QuartzCore.h>

@interface HomeViewController ()
@property(nonatomic,strong) UISwitch *menuSwitch;
@property(nonatomic,strong) UISegmentedControl *gamePicker;
@property(nonatomic,strong) UISlider *sizeSlider;
@property(nonatomic,strong) UILabel *sizeLabel;
@property(nonatomic,strong) UISegmentedControl *colorPicker;
@end

@implementation HomeViewController

- (UIColor *)bg { return [UIColor colorWithRed:0.055 green:0.065 blue:0.14 alpha:1]; }
- (UIColor *)cardColor { return [UIColor colorWithRed:0.13 green:0.15 blue:0.29 alpha:1]; }
- (UIColor *)accent { return [UIColor colorWithRed:0.30 green:0.43 blue:1 alpha:1]; }

- (UILabel *)label:(NSString *)text size:(CGFloat)size color:(UIColor *)color {
    UILabel *v = [UILabel new];
    v.text = text; v.font = [UIFont systemFontOfSize:size weight:UIFontWeightSemibold];
    v.textColor = color; return v;
}
- (UIView *)cardAtY:(CGFloat)y height:(CGFloat)h {
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(18, y, self.view.bounds.size.width-36, h)];
    v.backgroundColor = self.cardColor; v.layer.cornerRadius = 16;
    v.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:v]; return v;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"PCMxIOS";
    self.view.backgroundColor = self.bg;
    self.navigationController.navigationBar.prefersLargeTitles = NO;
    self.navigationController.navigationBar.barTintColor = self.bg;
    self.navigationController.navigationBar.titleTextAttributes = @{NSForegroundColorAttributeName:UIColor.whiteColor};
    self.navigationController.navigationBar.tintColor = UIColor.whiteColor;

    UIScrollView *scroll = [[UIScrollView alloc] initWithFrame:self.view.bounds];
    scroll.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:scroll];

    CGFloat w = self.view.bounds.size.width;
    UILabel *heading = [[UILabel alloc] initWithFrame:CGRectMake(22, 20, w-44, 34)];
    heading.text = @"MOBILE CONTROL CENTER";
    heading.textColor = [UIColor colorWithRed:.65 green:.72 blue:1 alpha:1];
    heading.font = [UIFont boldSystemFontOfSize:13];
    [scroll addSubview:heading];

    UIView *status = [[UIView alloc] initWithFrame:CGRectMake(18, 62, w-36, 92)];
    status.backgroundColor = self.cardColor; status.layer.cornerRadius = 16;
    status.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [scroll addSubview:status];
    UILabel *statusTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 14, status.bounds.size.width-32, 25)];
    statusTitle.text = @"PCMxIOS CONTROL"; statusTitle.textColor = UIColor.whiteColor;
    statusTitle.font = [UIFont boldSystemFontOfSize:17]; statusTitle.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [status addSubview:statusTitle];
    UILabel *statusSub = [[UILabel alloc] initWithFrame:CGRectMake(16, 46, status.bounds.size.width-32, 22)];
    statusSub.text = @"Thiết lập được lưu trên thiết bị";
    statusSub.textColor = [UIColor colorWithWhite:.76 alpha:1]; statusSub.font = [UIFont systemFontOfSize:13];
    statusSub.autoresizingMask = UIViewAutoresizingFlexibleWidth; [status addSubview:statusSub];

    UIView *menu = [[UIView alloc] initWithFrame:CGRectMake(18, 168, w-36, 72)];
    menu.backgroundColor = self.cardColor; menu.layer.cornerRadius = 16;
    menu.autoresizingMask = UIViewAutoresizingFlexibleWidth; [scroll addSubview:menu];
    UILabel *menuTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, menu.bounds.size.width-90, 26)];
    menuTitle.text = @"Floating Menu"; menuTitle.textColor = UIColor.whiteColor;
    menuTitle.font = [UIFont boldSystemFontOfSize:16]; menuTitle.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [menu addSubview:menuTitle];
    UILabel *menuDesc = [[UILabel alloc] initWithFrame:CGRectMake(16, 37, menu.bounds.size.width-90, 20)];
    menuDesc.text = @"Bật/tắt tùy chọn menu nổi"; menuDesc.textColor = [UIColor lightGrayColor];
    menuDesc.font = [UIFont systemFontOfSize:12]; menuDesc.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [menu addSubview:menuDesc];
    self.menuSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
    self.menuSwitch.on = [[NSUserDefaults standardUserDefaults] boolForKey:@"pcm_menu_enabled"];
    self.menuSwitch.onTintColor = self.accent;
    [self.menuSwitch addTarget:self action:@selector(menuChanged:) forControlEvents:UIControlEventValueChanged];
    self.menuSwitch.translatesAutoresizingMaskIntoConstraints = NO; [menu addSubview:self.menuSwitch];
    [NSLayoutConstraint activateConstraints:@[
        [self.menuSwitch.trailingAnchor constraintEqualToAnchor:menu.trailingAnchor constant:-16],
        [self.menuSwitch.centerYAnchor constraintEqualToAnchor:menu.centerYAnchor]
    ]];

    UIView *game = [self cardAtY:254 height:112];
    UILabel *gameTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, game.bounds.size.width-32, 24)];
    gameTitle.text = @"Game Profile"; gameTitle.textColor = UIColor.whiteColor;
    gameTitle.font = [UIFont boldSystemFontOfSize:16]; gameTitle.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [game addSubview:gameTitle];
    self.gamePicker = [[UISegmentedControl alloc] initWithItems:@[@"Free Fire",@"PUBG",@"Khác"]];
    self.gamePicker.frame = CGRectMake(14, 48, game.bounds.size.width-28, 36);
    self.gamePicker.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    NSInteger gameIndex = [[NSUserDefaults standardUserDefaults] integerForKey:@"pcm_game"];
    self.gamePicker.selectedSegmentIndex = MIN(gameIndex,2);
    [self.gamePicker addTarget:self action:@selector(gameChanged:) forControlEvents:UIControlEventValueChanged];
    [game addSubview:self.gamePicker];

    UIView *size = [self cardAtY:380 height:112];
    UILabel *sizeTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, 180, 24)];
    sizeTitle.text = @"Bubble Size"; sizeTitle.textColor = UIColor.whiteColor;
    sizeTitle.font = [UIFont boldSystemFontOfSize:16]; [size addSubview:sizeTitle];
    self.sizeLabel = [[UILabel alloc] initWithFrame:CGRectMake(size.bounds.size.width-70, 10, 52, 24)];
    self.sizeLabel.textAlignment = NSTextAlignmentRight; self.sizeLabel.textColor = UIColor.whiteColor;
    self.sizeLabel.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin; [size addSubview:self.sizeLabel];
    self.sizeSlider = [[UISlider alloc] initWithFrame:CGRectMake(16, 52, size.bounds.size.width-32, 30)];
    self.sizeSlider.minimumValue = 36; self.sizeSlider.maximumValue = 80;
    self.sizeSlider.value = [[NSUserDefaults standardUserDefaults] floatForKey:@"pcm_bubble_size"];
    if (self.sizeSlider.value < 36) self.sizeSlider.value = 52;
    self.sizeSlider.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [self.sizeSlider addTarget:self action:@selector(sizeChanged:) forControlEvents:UIControlEventValueChanged];
    [size addSubview:self.sizeSlider]; [self updateSizeLabel];

    UIView *color = [self cardAtY:506 height:102];
    UILabel *colorTitle = [[UILabel alloc] initWithFrame:CGRectMake(16, 10, 200, 24)];
    colorTitle.text = @"Bubble Color"; colorTitle.textColor = UIColor.whiteColor;
    colorTitle.font = [UIFont boldSystemFontOfSize:16]; [color addSubview:colorTitle];
    self.colorPicker = [[UISegmentedControl alloc] initWithItems:@[@"Blue",@"Purple",@"Orange"]];
    self.colorPicker.frame = CGRectMake(14, 48, color.bounds.size.width-28, 36);
    self.colorPicker.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.colorPicker.selectedSegmentIndex = MIN([[NSUserDefaults standardUserDefaults] integerForKey:@"pcm_color"],2);
    [self.colorPicker addTarget:self action:@selector(colorChanged:) forControlEvents:UIControlEventValueChanged];
    [color addSubview:self.colorPicker];

    UILabel *note = [[UILabel alloc] initWithFrame:CGRectMake(22, 620, w-44, 54)];
    note.text = @"Lưu ý: Các tùy chọn hiện được lưu trong app. Kết nối với tweak DEB sẽ được hoàn thiện ở bản tiếp theo.";
    note.textColor = [UIColor colorWithWhite:.68 alpha:1]; note.font = [UIFont systemFontOfSize:12];
    note.numberOfLines = 0; note.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [scroll addSubview:note];
    scroll.contentSize = CGSizeMake(w, 690);
}
- (void)menuChanged:(UISwitch *)sender {
    [[NSUserDefaults standardUserDefaults] setBool:sender.isOn forKey:@"pcm_menu_enabled"];
}
- (void)gameChanged:(UISegmentedControl *)sender {
    [[NSUserDefaults standardUserDefaults] setInteger:sender.selectedSegmentIndex forKey:@"pcm_game"];
}
- (void)sizeChanged:(UISlider *)sender {
    [[NSUserDefaults standardUserDefaults] setFloat:sender.value forKey:@"pcm_bubble_size"];
    [self updateSizeLabel];
}
- (void)updateSizeLabel { self.sizeLabel.text = [NSString stringWithFormat:@"%d",(int)self.sizeSlider.value]; }
- (void)colorChanged:(UISegmentedControl *)sender {
    [[NSUserDefaults standardUserDefaults] setInteger:sender.selectedSegmentIndex forKey:@"pcm_color"];
}
@end
