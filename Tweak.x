#import <UIKit/UIKit.h>

@interface SaveButtonHandler : NSObject
+ (void)saveCurrentScreen;
@end

@implementation SaveButtonHandler

+ (void)saveCurrentScreen {
    UIWindow *keyWindow = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) {
                    keyWindow = window;
                    break;
                }
            }
        }
        if (keyWindow) break;
    }
    
    if (!keyWindow) return;
    
    UIGraphicsBeginImageContextWithOptions(keyWindow.bounds.size, NO, [UIScreen mainScreen].scale);
    [keyWindow drawViewHierarchyInRect:keyWindow.bounds afterScreenUpdates:YES];
    UIImage *capturedImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    
    if (capturedImage) {
        UIImageWriteToSavedPhotosAlbum(capturedImage, nil, nil, nil);
        
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"تم الحفظ!"
                                                                       message:@"تم حفظ لقطة الشاشة في ألبوم الصور بنجاح."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"حسناً" style:UIAlertActionStyleDefault handler:nil]];
        [keyWindow.rootViewController presentViewController:alert animated:YES completion:nil];
    }
}

@end

// 1. تغيير الخلفية إلى اللون الأزرق
%hook UIViewController

- (void)viewDidLayoutSubviews {
    %orig;
    
    if ([self isKindOfClass:[UIAlertController class]]) {
        return;
    }
    
    self.view.backgroundColor = [UIColor systemBlueColor];
}

%end

// 2. إضافة زر الحفظ العائم على الشاشة
%hook UIWindow

- (void)makeKeyAndVisible {
    %orig;
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        UIButton *saveBtn = [UIButton buttonWithType:UIButtonTypeSystem];
        saveBtn.frame = CGRectMake(20, 60, 80, 38);
        saveBtn.backgroundColor = [UIColor whiteColor];
        [saveBtn setTitle:@"حفظ" forState:UIControlStateNormal];
        [saveBtn setTitleColor:[UIColor systemBlueColor] forState:UIControlStateNormal];
        saveBtn.titleLabel.font = [UIFont boldSystemFontOfSize:16];
        saveBtn.layer.cornerRadius = 12;
        saveBtn.layer.shadowColor = [UIColor blackColor].CGColor;
        saveBtn.layer.shadowOpacity = 0.2;
        saveBtn.layer.shadowOffset = CGSizeMake(0, 2);
        
        [saveBtn addTarget:[SaveButtonHandler class] action:@selector(saveCurrentScreen) forControlEvents:UIControlEventTouchUpInside];
        
        [self addSubview:saveBtn];
    });
}

%end
