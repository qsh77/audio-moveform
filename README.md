# audio-moveform

Flutter macOS 实时麦克风音频可视化组件，柱条波形效果模拟 iPhone 语音备忘录。

## 功能

- 真实麦克风输入，实时音量采集
- 柱条从右向左平滑滚动
- 柱条高度 12dp ~ 58dp，间距 6dp
- EMA 平滑算法，避免抖动

## 前置条件

- Flutter SDK >= 3.11
- macOS 开发环境 (Xcode)

## 运行

```bash
flutter pub get
flutter run -d macos
```

首次运行会弹出麦克风权限请求，点击允许后即可使用。

## 权限说明

macOS 需要以下权限配置（已在项目中完成）：
- `Info.plist`: NSMicrophoneUsageDescription
- `DebugProfile.entitlements` / `Release.entitlements`: com.apple.security.device.audio-input
