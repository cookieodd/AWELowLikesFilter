# AWELowLikesFilter

抖音低赞视频过滤插件，过滤推荐页低点赞数的视频。

## 功能

- 过滤推荐页低于指定点赞数的视频
- 设置入口在抖音设置页顶部
- 设置为 0 则不过滤

## 安装

1. 编译 dylib
```bash
make
```

2. 将 `.theos/obj/AWELowLikesFilter.dylib` 通过 TrollStore 注入抖音

## 使用

1. 打开抖音 → 我 → 设置
2. 顶部 `@cookieodd` 分区 → 低赞过滤
3. 输入最低点赞数阈值

## 要求

- iOS 15.0+
- Theos 编译环境
- TrollStore 注入

## 作者

@cookieodd
