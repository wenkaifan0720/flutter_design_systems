#!/bin/bash
# Builds the two windows, each an app of its own, and the driver beside them. Nothing runs.
set -euo pipefail
cd "$(dirname "$0")"
app() {
  mkdir -p "$1.app/Contents/MacOS"
  cat >"$1.app/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>proof.$1</string>
<key>CFBundleName</key><string>$1</string>
<key>CFBundleExecutable</key><string>$1</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>NSPrincipalClass</key><string>NSApplication</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
  xcrun swiftc -swift-version 5 -suppress-warnings -O -target arm64-apple-macos26.0 "$2" -o "$1.app/Contents/MacOS/$1"
  codesign -f -s - "$1.app"
}
app Hands window.swift
app Parts parts.swift
xcrun swiftc -swift-version 5 -suppress-warnings -O -target arm64-apple-macos26.0 driver.swift -o driver
