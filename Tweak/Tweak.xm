// 低赞过滤，简单粗暴
// @cookieodd

#import "AWELowLikesFilter.h"

static NSString *const kMinLikesKey = @"AWELowLikesFilterMinLikes";

// 过滤核心
%hook AWEHotListDataController

- (id)transferAwemeListIfNeededWithArray:(id)arg1 isInitFetch:(BOOL)arg2 {
    NSArray *orig = %orig;
    if (!orig || orig.count == 0) return orig;

    NSInteger threshold = [[NSUserDefaults standardUserDefaults]
        integerForKey:kMinLikesKey];
    if (threshold <= 0) return orig;

    NSMutableArray *filtered = [NSMutableArray arrayWithCapacity:orig.count];
    for (id obj in orig) {
        if (![obj isKindOfClass:%c(AWEAwemeModel)]) {
            [filtered addObject:obj];
            continue;
        }
        AWEAwemeModel *m = (AWEAwemeModel *)obj;
        // 广告不管
        if (m.isAds) {
            [filtered addObject:obj];
            continue;
        }
        // 拿点赞数
        NSNumber *digg = m.statistics ? m.statistics.diggCount : nil;
        if (!digg || digg.integerValue >= threshold) {
            [filtered addObject:obj];
        }
    }
    return filtered;
}

%end

// 设置页入口
%hook AWESettingsViewModel

- (NSArray *)sectionDataArray {
    NSArray *orig = %orig;
    if (!orig) return orig;

    BOOL isMain = NO;
    BOOL exists = NO;
    for (id section in orig) {
        NSString *title = [section valueForKey:@"sectionHeaderTitle"];
        if ([title isEqualToString:@"账号"]) isMain = YES;
        if ([title isEqualToString:@"@cookieodd"]) exists = YES;
    }
    if (!isMain || exists) return orig;

    NSInteger curVal = [[NSUserDefaults standardUserDefaults]
        integerForKey:kMinLikesKey];

    AWESettingItemModel *item = [[%c(AWESettingItemModel) alloc] init];
    item.identifier = @"AWELowLikesFilter";
    item.title = @"低赞过滤";
    item.detail = [NSString stringWithFormat:@"%ld", (long)curVal];
    item.svgIconImageName = @"ic_heart_outlined_20";
    item.cellType = 26;
    item.colorStyle = 2;
    item.isEnable = YES;

    __weak typeof(self) weakSelf = self;
    __block AWESettingItemModel *blockItem = item;
    item.cellTappedBlock = ^{
        id delegate = [weakSelf controllerDelegate];
        if (![delegate isKindOfClass:[UIViewController class]]) return;
        UIViewController *vc = (UIViewController *)delegate;

        NSInteger cur = [[NSUserDefaults standardUserDefaults]
            integerForKey:kMinLikesKey];

        UIAlertController *alert = [UIAlertController
            alertControllerWithTitle:@"请输入过滤值"
                             message:nil
                      preferredStyle:UIAlertControllerStyleAlert];

        [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
            tf.text = cur > 0 ?
                [NSString stringWithFormat:@"%ld", (long)cur] : @"";
            tf.keyboardType = UIKeyboardTypeNumberPad;
            tf.placeholder = @"设置0为不过滤";
        }];

        [alert addAction:[UIAlertAction actionWithTitle:@"取消"
            style:UIAlertActionStyleCancel handler:nil]];

        [alert addAction:[UIAlertAction actionWithTitle:@"确认"
            style:UIAlertActionStyleDefault
            handler:^(UIAlertAction *a) {
                NSString *text = alert.textFields.firstObject.text;
                NSScanner *scanner = [NSScanner scannerWithString:text];
                NSInteger value = 0;
                if (![scanner scanInteger:&value] || !scanner.isAtEnd) return;
                if (value < 0) value = 0;
                [[NSUserDefaults standardUserDefaults]
                    setInteger:value forKey:kMinLikesKey];
                [[NSUserDefaults standardUserDefaults] synchronize];
                blockItem.detail = [NSString stringWithFormat:@"%ld", (long)value];
                id ctrl = [weakSelf controllerDelegate];
                if ([ctrl respondsToSelector:@selector(tableView)]) {
                    UITableView *tv = [ctrl valueForKey:@"tableView"];
                    [tv reloadData];
                }
            }]];

        [vc presentViewController:alert animated:YES completion:nil];
    };

    AWESettingSectionModel *section = [[%c(AWESettingSectionModel) alloc] init];
    section.type = 0;
    section.sectionHeaderHeight = 40;
    section.sectionHeaderTitle = @"@cookieodd";
    section.itemArray = @[item];

    NSMutableArray *arr = [NSMutableArray arrayWithArray:orig];
    [arr insertObject:section atIndex:0];
    return arr;
}

%end
