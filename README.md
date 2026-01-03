# MacClipboardManager

A lightweight, native macOS clipboard manager built with Swift and SwiftUI. Access your clipboard history instantly with a global hotkey.

![macOS](https://img.shields.io/badge/macOS-14.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

- **Global Hotkey**: Press `Cmd + Option + C` anywhere to access your clipboard history
- **Fast Search**: Instantly filter through your clipboard entries
- **Keyboard Navigation**: Use arrow keys to navigate, Enter to select
- **Persistent Storage**: Your clipboard history survives app restarts
- **Lightweight**: Native Swift app, minimal resource usage
- **Menu Bar App**: Lives quietly in your menu bar, no dock icon
- **Privacy Focused**: All data stored locally on your machine

## Screenshots

The app appears as a floating overlay when you press the hotkey:

```
┌─────────────────────────────────────────────┐
│ 🔍 Search clipboard history...              │
├─────────────────────────────────────────────┤
│ ▶ First copied item                    now  │
│   Second copied item               2m ago   │
│   Third copied item                5m ago   │
│   ...                                       │
└─────────────────────────────────────────────┘
```

## Requirements

- macOS 14.0 (Sonoma) or later
- Xcode Command Line Tools (for building from source)

## Installation

### Option 1: Download Pre-built App (Recommended)

1. Go to the [Releases](../../releases) page
2. Download the latest `ClipboardManager.app.zip`
3. Unzip and drag `ClipboardManager.app` to your `/Applications` folder
4. Open the app from Applications

### Option 2: Build from Source

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/MacClipboardManager.git
cd MacClipboardManager

# Build and install
./scripts/install.sh
```

Or build manually:

```bash
# Build the app
./scripts/build.sh

# The app bundle will be at: build/ClipboardManager.app
# Copy to Applications
cp -r build/ClipboardManager.app /Applications/

# Run the app
open /Applications/ClipboardManager.app
```

## Granting Permissions

For the global hotkey (`Cmd + Option + C`) to work, you need to grant Accessibility permissions:

1. Open **System Settings**
2. Go to **Privacy & Security** → **Accessibility**
3. Click the **+** button
4. Navigate to `/Applications/` and select `ClipboardManager.app`
5. Make sure the checkbox next to ClipboardManager is **enabled**

> **Note**: The app will prompt you to grant permissions on first launch. If the hotkey doesn't work, check that permissions are properly granted.

## Usage

### Opening Clipboard History

- **Global Hotkey**: Press `Cmd + Option + C` from anywhere
- **Menu Bar**: Click the clipboard icon in your menu bar

### Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `↑` / `↓` | Navigate through items |
| `Enter` | Copy selected item to clipboard |
| `Escape` | Close the popup |
| Type anything | Search/filter items |

### Menu Bar Options

Right-click (or click) the menu bar icon for options:
- **Show Clipboard History**: Open the clipboard popup
- **Clear History**: Delete all saved clipboard entries
- **Quit**: Exit the application

## Configuration

### Data Storage

Clipboard history is stored at:
```
~/Library/Application Support/ClipboardManager/clipboard_history.json
```

### Limits

- Maximum 1000 clipboard entries stored
- Only text content is captured (images/files not supported)
- Duplicate entries are automatically deduplicated

## Uninstalling

Run the uninstall script:

```bash
./scripts/uninstall.sh
```

Or manually:

1. Quit ClipboardManager from the menu bar
2. Delete `/Applications/ClipboardManager.app`
3. Optionally delete data: `rm -rf ~/Library/Application\ Support/ClipboardManager`

## Building for Development

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/MacClipboardManager.git
cd MacClipboardManager

# Build debug version
swift build

# Run debug version
swift run

# Build release version
swift build -c release
```

## Project Structure

```
MacClipboardManager/
├── Package.swift                 # Swift package manifest
├── README.md
├── LICENSE
├── Resources/
│   └── Info.plist               # App bundle metadata
├── scripts/
│   ├── build.sh                 # Build script
│   ├── install.sh               # Install script
│   └── uninstall.sh             # Uninstall script
└── Sources/ClipboardManager/
    ├── App/
    │   └── ClipboardManagerApp.swift    # Main app entry
    ├── Models/
    │   └── ClipboardItem.swift          # Data model
    ├── Services/
    │   ├── ClipboardMonitor.swift       # Clipboard polling
    │   ├── ClipboardStorage.swift       # Persistence
    │   └── HotkeyManager.swift          # Global hotkey
    └── Views/
        ├── ClipboardPopupView.swift     # Main UI
        └── PopupWindowController.swift  # Window management
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Known Issues

- First launch may require manually granting Accessibility permissions
- The app needs to be running to capture clipboard entries

## Roadmap

- [ ] Support for image clipboard entries
- [ ] Customizable hotkey
- [ ] Favorite/pin items
- [ ] Sync across devices
- [ ] Auto-start on login option

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Built with Swift and SwiftUI
- Inspired by clipboard managers like Alfred, Raycast, and Maccy
