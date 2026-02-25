# Health Reminder

[English](README.md)

一款 macOS 菜单栏定时休息提醒工具，使用 Swift 和 SwiftUI 构建。

## 功能特性

- 菜单栏常驻运行（不占用 Dock 栏）
- 可配置工作间隔（5-120 分钟）
- 可配置休息时长（1-30 分钟）
- 全屏半透明休息提醒界面，带倒计时进度环
- 支持跳过休息
- 启动后自动开始计时
- 支持开机自动启动
- 设置跨重启持久化

## 界面说明

### 菜单栏

应用常驻于菜单栏，显示计时器图标和剩余工作时间。

### 休息提醒

到达休息时间时，会弹出全屏半透明遮罩，显示倒计时进度环和跳过按钮。

## 系统要求

- macOS 12.0+
- Xcode 14+ 或 Swift 5.7+ 工具链

## 编译构建

### 使用 Swift Package Manager

```bash
# 编译当前架构
swift build -c release

# 编译 Apple Silicon 版本
swift build -c release --arch arm64

# 编译 Intel 版本
swift build -c release --arch x86_64
```

### 打包为 .app

```bash
# 创建 .app 目录结构
APP_DIR="Health Reminder.app"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

# 复制二进制文件和资源
cp .build/release/HealthReminder "$APP_DIR/Contents/MacOS/HealthReminder"
cp HealthReminder/Info.plist "$APP_DIR/Contents/Info.plist"
cp HealthReminder/Resources/AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"

# Ad-hoc 签名
codesign --force --deep --sign - "$APP_DIR"
```

### 制作 DMG 安装包

```bash
hdiutil create -volname "Health Reminder" -srcfolder . -ov -format UDZO HealthReminder.dmg
```

## 项目结构

```
HealthReminder/
├── Models/
│   ├── UserSettings.swift       # 用户设置模型
│   └── TimerState.swift         # 计时器状态枚举
├── ViewModels/
│   └── TimerViewModel.swift     # 计时器逻辑与状态管理
├── Views/
│   ├── SettingsView.swift       # 设置窗口界面
│   └── RestReminderView.swift   # 全屏休息提醒界面
├── Services/
│   ├── UserDefaultsService.swift    # 设置持久化服务
│   ├── WindowManager.swift          # 窗口生命周期管理
│   └── LaunchAtLoginService.swift   # 开机启动管理
├── Resources/
│   └── AppIcon.icns             # 应用图标
├── AppDelegate.swift            # 菜单栏与应用生命周期
├── HealthReminderApp.swift      # 应用入口
└── Info.plist                   # 应用配置
```

## 架构设计

应用采用 **MVVM** 架构模式：

- **Model**：`UserSettings` 和 `TimerState` 定义数据结构
- **ViewModel**：`TimerViewModel` 管理计时器逻辑、状态转换和进度计算
- **View**：SwiftUI 视图实现设置和休息提醒界面
- **Services**：单例服务处理持久化、窗口管理和登录项

## 注意事项

- 应用使用 Ad-hoc 签名进行本地分发。首次运行时，macOS Gatekeeper 可能会阻止运行。可执行以下命令解除限制：
  ```bash
  xattr -cr /path/to/Health\ Reminder.app
  ```
- 正式分发需要 Apple 开发者账号进行签名和公证。

## 许可证

MIT
