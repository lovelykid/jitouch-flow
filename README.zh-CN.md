# Jitouch Flow

Jitouch Flow 是基于 [Jitouch 2.82.1](https://github.com/JitouchApp/Jitouch) 的 Apple Silicon 手势工具，支持 MacBook 触控板、妙控板和妙控鼠标。它保留经典手势，改善触控板移动和缩放窗口时的跟手性，并从菜单栏打开独立设置窗口。

[下载 Apple Silicon 版](https://github.com/lovelykid/jitouch-flow/releases/latest) · [English](README.md)

## 安装

1. 退出所有正在运行的 Jitouch，包括 Jitouch Classic Test。如果旧版偏好面板会在登录时重新启动 Jitouch，请先在旧面板里关闭它。
2. 解压 `Jitouch-Flow-1.0.0-arm64.zip`，把 **Jitouch Flow.app** 拖进「应用程序」，再打开。
3. 在「系统设置 → 隐私与安全性 → 辅助功能」允许 Jitouch Flow。如果手势仍无反应，从菜单栏点 **Check Permissions…** 并检查「输入监控」。授权后退出并重新打开应用。
4. 从菜单栏点 **Open Preferences…** 配置手势。如需开机启动，可在「系统设置 → 通用 → 登录项与扩展」添加应用。

首发包是 arm64，部署目标为 macOS 12.0，已在搭载 M1 Max 的 macOS 27 上实测。应用采用临时签名，未经 Apple 公证。如果系统拦截首次打开，请先检查提示，确认信任来源后可在「隐私与安全性」中选择「仍要打开」。

Jitouch Flow 沿用 282109 测试版的设置域，你之前添加的测试版手势可以继续使用。改名后 macOS 可能会要求重新授权。

## 移动和缩放窗口

在 **Trackpad** 设置中，将 **One-Fix One-Slide** 绑定到 **Move / Resize**。左侧一指按住，右侧一指下滑进入移动模式，上滑进入缩放模式。抬起右指，用剩下的一指调整窗口，轻点退出。

窗口支持取决于目标应用提供的 macOS 辅助功能接口。菜单栏中的 **Show Window Gesture Icon** 和 **Show Character Strokes** 可以分别控制窗口手势提示图标和字符笔迹。

## 源码构建与许可证

在装有 Xcode 的 Mac 上运行 `bash scripts/build-local.sh`。编译产物位于 `build/local/Build/Products/Release/Jitouch Flow.app`，内含设置窗口。发布标签提供与安装包对应的源码。

保留原作者 Supasorn Suwajanakorn、Sukolsak Sakshuwong 及 Aaron Kollasch 的版权声明，按 [GPL-3.0](LICENSE) 发布。
