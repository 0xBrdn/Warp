<div align="center">

# Warp

**Zero-latency multi-display cursor teleportation for macOS.**

[![Platform](https://img.shields.io/badge/macOS-13.0%2B-000000?style=flat-square&logo=apple&logoColor=white)](https://developer.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9-F05138?style=flat-square&logo=swift&logoColor=white)](https://swift.org)
[![Dependencies](https://img.shields.io/badge/dependencies-none-388bfd?style=flat-square)](#architecture)
[![License](https://img.shields.io/badge/license-MIT-2ea043?style=flat-square)](LICENSE)

</div>

---

Warp is a lightweight menu bar utility (`LSUIElement`) that eliminates repetitive mouse travel across multi-monitor setups. Double-tapping `Option` (`⌥`) teleports the hardware cursor directly to the center of the frontmost window on the next display.

<p align="center">
  <img src="assets/warp-architecture.png" alt="Warp Multi-Display Architecture" width="780">
</p>

## Quick Start

```bash
git clone https://github.com/0xBrdn/Warp.git
cd Warp
open Package.swift
```

1. Press `Cmd + R` in Xcode to build and run.
2. Grant Accessibility permissions in **System Settings > Privacy & Security > Accessibility**.
3. Double-tap `⌥` (`< 300ms`) to warp between displays.

## Architecture

| Component | API / Mechanism | Role |
| :--- | :--- | :--- |
| **Input Monitor** | `NSEvent.addGlobalMonitorForEvents` | Captures isolated `.flagsChanged` `Option` double-taps without intercepting `⌥` keybindings. |
| **Window Query** | `CGWindowListCopyWindowInfo` | Filters on-screen layer-`0` application windows to locate the active target window bounds. |
| **Space Mapping** | `NSScreen` + `CGPoint` | Translates Cocoa bottom-left coordinates into CoreGraphics top-left display coordinates. |
| **Cursor Dispatch** | `CGWarpMouseCursorPosition` | Moves the hardware pointer instantaneously without cursor decoupling. |

## License

[MIT License](LICENSE)
