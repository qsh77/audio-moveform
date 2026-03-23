# Flutter 麦克风音频可视化组件设计说明

## 需求分析
本项目旨在开发一个 Flutter 音频可视化组件，初始目标平台为 macOS。组件需捕获真实的设备麦克风输入，提取实时音量数据，并以柱状图的形式动态展示。视觉效果需模拟 iPhone 语音备忘录的波形动画，数据自右向左平滑流动。柱条具有固定间距（6dp）和受限的高度范围（12dp - 58dp）。

## macOS 麦克风权限需求
由于目标平台为 macOS，必须在原生配置中声明并请求麦克风访问权限。
1. **Info.plist 配置**：需要在 `macos/Runner/Info.plist` 中添加 `NSMicrophoneUsageDescription` 键，并提供合理的权限请求说明（例如：“App需要访问麦克风以显示音频波形”）。
2. **Entitlements 配置**：如果启用了 App Sandbox，需要在 `macos/Runner/DebugProfile.entitlements` 和 `macos/Runner/Release.entitlements` 中添加 `<key>com.apple.security.device.audio-input</key><true/>` 开启硬件录音权限。
3. **运行时请求**：使用 `permission_handler` 插件在代码层面动态请求并检查麦克风权限状态。

## 录音与实时音量采集方案
采用成熟的第三方 Flutter 插件来处理音频输入和数据提取。
- **推荐插件**：`record`。该插件支持监听振幅（Amplitude），可以直接获取分贝（dB）值，接口简单且跨平台支持良好。
- **数据采集**：开启录音后，监听 `record` 提供的 `onAmplitudeChanged` 数据流。建议以固定的时间间隔（如每 50ms 采样一次）获取当前音量的分贝值，作为驱动动画的原始数据。

## 音量平滑和高度映射方案
麦克风获取的瞬时音量（通常为负数分贝 dB，范围一般在 -120dB 到 0dB 之间）需要经过处理才能平滑地映射到 UI 上的柱条高度。
1. **分贝归一化**：将有效的 dB 值映射到 `[0.0, 1.0]` 区间。例如设定底噪阈值为 -45dB，最大值为 0dB。低于 -45dB 的统一视为静音（0.0）。
2. **高度映射**：将归一化后的值映射到需求的高度范围 `[12.0, 58.0]` dp。
   - 基础计算：`height = 12.0 + (58.0 - 12.0) * normalized_volume`
3. **数据平滑（关键）**：真实麦克风数据会有较大抖动，为了避免柱条高度跳变，需对相邻数据点进行插值平滑（低通滤波）。可使用指数滑动平均（EMA）公式：`currentHeight = alpha * newHeight + (1 - alpha) * previousHeight`，调整 `alpha` 值以获得理想的阻尼感。

## 动画方案
为了实现类似 iPhone 语音备忘录的“数据从右向左流动”及平滑过渡效果：
1. **数据队列维护**：维护一个固定长度的音量数据队列（List）。队列长度根据屏幕/容器宽度、柱条宽度及 6dp 的固定间距计算得出。
2. **向左滑动位移**：
   - 每当获取到新的采样数据，将其推入队列最右侧，并弹出最左侧的旧数据。
   - 视觉上，不能仅仅是数组数据的替换，这会导致一帧一帧的“跳跃”。需要引入 `AnimationController` 驱动画布（Canvas）整体向左平移（Translate）。
   - 在两次数据采样的时间间隔内（如 50ms），画布向左平移一个单位距离（柱宽 + 6dp）。动画结束后重置画布偏移，并在下一次绘制时应用新的数组排列，形成无缝滚动的视觉错觉。
3. **高度形变动画**：除整体左移外，利用 Flutter 的 `lerpDouble` 或动画机制，让最新生成的柱条高度在生成周期内平滑增长，使波形的起伏更具呼吸感。采用 `CustomPainter` 进行底层绘制以保证高频刷新的性能。

## 文件结构建议
建议将音频处理与 UI 渲染分离，保持高内聚低耦合：
```text
lib/
├── core/
│   └── audio_recorder_service.dart   // 封装麦克风权限请求、录音控制和数据流转逻辑
├── models/
│   └── audio_bar_data.dart           // 柱条数据模型（当前高度、目标高度等）
├── ui/
│   ├── visualizer_widget.dart        // 可视化组件容器，负责状态管理和 AnimationController 控制
│   └── visualizer_painter.dart       // CustomPainter 实现，负责具体的绘制细节（圆角、高度、固定间距和画布平移）
└── main.dart                         // 应用入口及测试页面
```

## 开发步骤
1. **环境配置**：完成 macOS 原生端（Info.plist、Entitlements）的麦克风权限配置。
2. **数据打通**：集成 `permission_handler` 和 `record` 插件，实现 `audio_recorder_service.dart`，成功获取权限并在控制台打印出实时的 dB 数据流。
3. **算法实现**：编写音量转换与平滑算法，将原始 dB 数据稳定地映射至指定的 `[12.0, 58.0]` 高度范围。
4. **静态 UI 构建**：实现 `visualizer_painter.dart`，使用模拟的静态数组进行绘制，确保柱条样式、高度限制及 6dp 的固定间距符合要求。
5. **动态交互连调**：在 `visualizer_widget.dart` 中绑定真实数据流与动画控制器。实现队列的先进先出更新，以及基于 `CustomPainter` 的平滑左移与高度渐变效果。
6. **参数调优**：在 macOS 真实环境下运行，针对人声说话的频率和表现，微调采样间隔、归一化阈值、平滑系数以及动画插值曲线，逼近 iPhone 语音备忘录的自然顺滑体验。