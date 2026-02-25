# Health Reminder

[中文说明](README_CN.md)

A macOS menu bar application that reminds you to take regular breaks. Built with Swift and SwiftUI.

## Features

- Menu bar resident app (no Dock icon)
- Configurable work interval (5-120 minutes)
- Configurable rest duration (1-30 minutes)
- Full-screen semi-transparent rest reminder with countdown progress ring
- Skip rest option
- Auto-start timer on launch
- Launch at login support
- Settings persistence across restarts

## Screenshots

### Menu Bar

The app lives in your menu bar with a timer icon showing remaining work time.

### Rest Reminder

When it's time to rest, a full-screen overlay appears with a countdown progress ring and skip button.

## Requirements

- macOS 12.0+
- Xcode 14+ or Swift 5.7+ toolchain

## Build

### Using Swift Package Manager

```bash
# Build for current architecture
swift build -c release

# Build for Apple Silicon
swift build -c release --arch arm64

# Build for Intel
swift build -c release --arch x86_64
```

### Package as .app

```bash
# Create .app bundle structure
APP_DIR="Health Reminder.app"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

# Copy binary and resources
cp .build/release/HealthReminder "$APP_DIR/Contents/MacOS/HealthReminder"
cp HealthReminder/Info.plist "$APP_DIR/Contents/Info.plist"
cp HealthReminder/Resources/AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"

# Ad-hoc code sign
codesign --force --deep --sign - "$APP_DIR"
```

### Create DMG Installer

```bash
hdiutil create -volname "Health Reminder" -srcfolder . -ov -format UDZO HealthReminder.dmg
```

## Project Structure

```
HealthReminder/
├── Models/
│   ├── UserSettings.swift       # User preferences model
│   └── TimerState.swift         # Timer state enum
├── ViewModels/
│   └── TimerViewModel.swift     # Timer logic and state management
├── Views/
│   ├── SettingsView.swift       # Settings window UI
│   └── RestReminderView.swift   # Full-screen rest reminder UI
├── Services/
│   ├── UserDefaultsService.swift    # Settings persistence
│   ├── WindowManager.swift          # Window lifecycle management
│   └── LaunchAtLoginService.swift   # Login item management
├── Resources/
│   └── AppIcon.icns             # Application icon
├── AppDelegate.swift            # Menu bar and app lifecycle
├── HealthReminderApp.swift      # App entry point
└── Info.plist                   # App configuration
```

## Architecture

The app follows the **MVVM** pattern:

- **Model**: `UserSettings` and `TimerState` define data structures
- **ViewModel**: `TimerViewModel` manages timer logic, state transitions, and progress calculation
- **View**: SwiftUI views for settings and rest reminder
- **Services**: Singleton services handle persistence, window management, and login items

## Notes

- The app uses Ad-hoc code signing for local distribution. On first launch, macOS Gatekeeper may block it. To allow execution:
  ```bash
  xattr -cr /path/to/Health\ Reminder.app
  ```
- For production distribution, an Apple Developer account is required for proper signing and notarization.

## License

MIT
