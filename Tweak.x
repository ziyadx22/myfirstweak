#import <UIKit/UIKit.h>

%hook UIViewController

- (void)viewDidLayoutSubviews {
    %orig;
    
    // التحقق من عدم تكرار الطبقة اللونية
    for (CALayer *layer in self.view.layer.sublayers) {
        if ([layer.name isEqualToString:@"CustomBlueWhiteGradient"]) {
            layer.frame = self.view.bounds;
            return;
        }
    }
    
    // إنشاء تدرج لوني بين الأزرق والأبيض
    CAGradientLayer *gradient = [CAGradientLayer layer];
    gradient.name = @"CustomBlueWhiteGradient";
    gradient.frame = self.view.bounds;
    gradient.colors = @[
        (id)[UIColor systemBlueColor].CGColor,
        (id)[UIColor whiteColor].CGColor
    ];
    
    [self.view.layer insertSublayer:gradient atIndex:0];
}

%end
