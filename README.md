<div align="center">

<img src="assets/logo.png" alt="Warp Logo" width="84" height="84">

# Warp

**Zero-latency multi-display cursor teleportation for macOS.**

[![Release](https://img.shields.io/github/v/release/0xBrdn/Warp?style=flat-square&color=58a6ff)](https://github.com/0xBrdn/Warp/releases/latest)
[![Platform](https://img.shields.io/badge/macOS-13.0%2B-000000?style=flat-square&logo=apple&logoColor=white)](https://developer.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9-F05138?style=flat-square&logo=swift&logoColor=white)](https://swift.org)
[![License](https://img.shields.io/badge/license-MIT-2ea043?style=flat-square)](LICENSE)

</div>

---

Warp is a lightweight menu bar utility (`LSUIElement`) that eliminates repetitive mouse travel across multi-monitor setups. Double-tapping `Option` (`⌥`) teleports the hardware cursor directly to the center of the frontmost window on the next display.

<p align="center">
  <img src="assets/warp-architecture.png" alt="Warp Multi-Display Architecture" width="780">
</p>

## Installation

### Prebuilt Binary

1. Download `Warp-1.0.0-macOS.zip` from [Releases](https://github.com/0xBrdn/Warp/releases/latest).
2. Unzip and move `Warp.app` to `/Applications`.
3. Open **System Settings > Privacy & Security > Accessibility** and enable **Warp**.

### Build from Source

```bash
git clone https://github.com/0xBrdn/Warp.git
cd Warp
./install.sh
```

`install.sh` compiles the release binary, bundles `/Applications/Warp.app` with its icon, registers it as a login item, and launches it.

## Usage

- Double-tap `⌥` (`< 300ms`) to jump the cursor to the center of the active window on the next display.
- Use the menu bar icon (`cursorarrow.motionlines`) to trigger a manual warp or quit.

## Architecture

| Component | API / Mechanism | Role |
| :--- | :--- | :--- |
| **Input Monitor** | `NSEvent.addGlobalMonitorForEvents` | Captures isolated `.flagsChanged` `Option` double-taps without intercepting `⌥` keybindings. |
| **Window Query** | `CGWindowListCopyWindowInfo` | Filters on-screen layer-`0` application windows to locate the active target window bounds. |
| **Space Mapping** | `NSScreen` + `CGPoint` | Translates Cocoa bottom-left coordinates into CoreGraphics top-left display coordinates. |
| **Cursor Dispatch** | `CGWarpMouseCursorPosition` | Moves the hardware pointer instantaneously without cursor decoupling. |

## License

[MIT License](LICENSE)
