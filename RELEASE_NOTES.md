## Jitouch Flow 1.0.0

首个公开版本，基于已实测的 282109 构建。发布包面向 Apple Silicon（arm64）。

- 左指固定、右指下滑移动窗口，上滑调整大小。移动和缩放连续跟随当前光标位置，缩放时光标可以越过窗口边缘。
- 处理部分应用在开启增强辅助功能时给窗口位置或尺寸变化加动画的问题。
- 独立设置窗口支持添加和修改触控板、妙控鼠标和字符手势。
- 可分别隐藏窗口手势提示图标和字符笔迹。
- 沿用 282109 测试版的手势配置。

解压附件，将 **Jitouch Flow.app** 移到「应用程序」。先退出旧版，再打开新版并按需授予辅助功能和输入监控。首发包为临时签名，未经 Apple 公证。详细说明见仓库 README。

Based on Jitouch 2.82.1 and distributed under GPL-3.0. The release tag contains the corresponding source.
