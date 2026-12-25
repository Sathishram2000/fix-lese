#!/bin/bash
# Builds Fix Lese.app. Usage: ./build.sh [--install]   (--install copies it to /Applications and launches it)
set -euo pipefail
cd "$(dirname "$0")"

APP="build/Fix Lese.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -swift-version 5 -target arm64-apple-macos14 Sources/main.swift -o build/FixLese-arm64
swiftc -O -swift-version 5 -target x86_64-apple-macos14 Sources/main.swift -o build/FixLese-x86_64
lipo -create build/FixLese-arm64 build/FixLese-x86_64 -output "$APP/Contents/MacOS/FixLese"
rm build/FixLese-arm64 build/FixLese-x86_64

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Fix Lese</string>
  <key>CFBundleDisplayName</key><string>Fix Lese</string>
  <key>CFBundleIdentifier</key><string>com.fixlese.app</string>
  <key>CFBundleExecutable</key><string>FixLese</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST

# Ad-hoc sign so Accessibility permission and Launch at Login stick to this build.
codesign --force --deep --sign - "$APP"
echo "Built: $APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x FixLese || true
  rm -rf "/Applications/Fix Lese.app"
  cp -R "$APP" /Applications/
  open "/Applications/Fix Lese.app"
  echo "Installed to /Applications and launched."
fi
