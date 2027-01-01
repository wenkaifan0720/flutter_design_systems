#!/bin/bash
# Builds the window, an app of its own, and the driver beside it. Nothing runs.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p Hands.app/Contents/MacOS
cat >Hands.app/Contents/Info.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>proof.hands</string>
<key>CFBundleName</key><string>Hands</string>
<key>CFBundleExecutable</key><string>Hands</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>NSPrincipalClass</key><string>NSApplication</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
xcrun swiftc -swift-version 5 -suppress-warnings -O -target arm64-apple-macos26.0 window.swift -o Hands.app/Contents/MacOS/Hands
codesign -f -s - Hands.app
xcrun swiftc -swift-version 5 -suppress-warnings -O -target arm64-apple-macos26.0 driver.swift -o driver
