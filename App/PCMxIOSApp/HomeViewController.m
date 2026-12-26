#import "HomeViewController.h"

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"PCMxIOS";
    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.09 blue:0.18 alpha:1];

    UILabel *subtitle = [[UILabel alloc] initWithFrame:CGRectMake(22, 110, self.view.bounds.size.width - 44, 48)];
    subtitle.text = @"MOBILE CONTROL CENTER";
    subtitle.textColor = [UIColor colorWithRed:0.72 green:0.74 blue:1 alpha:1];
    subtitle.font = [UIFont boldSystemFontOfSize:14];
    [self.view addSubview:subtitle];

    NSArray *rows = @[@"Floating Menu", @"Mouse Settings", @"Key Mapping", @"Joystick", @"Game Profiles", @"About"];
    CGFloat y = 170;
    for (NSString *row in rows) {
        UIView *card = [[UIView alloc] initWithFrame:CGRectMake(18, y, self.view.bounds.size.width - 36, 58)];
        card.backgroundColor = [UIColor colorWithRed:0.19 green:0.20 blue:0.42 alpha:1];
        card.layer.cornerRadius = 12;

        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, card.bounds.size.width - 32, 58)];
        label.text = row;
        label.textColor = UIColor.whiteColor;
        label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
        [card addSubview:label];
        [self.view addSubview:card];
        y += 68;
    }
}
@end
