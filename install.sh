#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/Applications/Warp.app"

swift build -c release

pkill -x Warp 2>/dev/null || true
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

cp .build/release/Warp "$APP_DIR/Contents/MacOS/Warp"
cp Info.plist "$APP_DIR/Contents/Info.plist"
cp assets/AppIcon.icns "$APP_DIR/Contents/Resources/AppIcon.icns"

touch "$APP_DIR"

osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/Warp.app", hidden:true}' >/dev/null 2>&1 || true

open "$APP_DIR"
