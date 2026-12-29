#!/bin/bash
# Builds Fix Lese.app.
# Usage: ./build.sh            build only        -> build/Fix Lese.app
#        ./build.sh --install  build, copy to /Applications and launch
#        ./build.sh --zip      build and package -> build/FixLese.zip (upload this to a GitHub Release)
set -euo pipefail
cd "$(dirname "$0")"

APP="build/Fix Lese.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -swift-version 5 -target arm64-apple-macos14 Sources/main.swift -o build/FixLese-arm64
swiftc -O -swift-version 5 -target x86_64-apple-macos14 Sources/main.swift -o build/FixLese-x86_64
lipo -create build/FixLese-arm64 build/FixLese-x86_64 -output "$APP/Contents/MacOS/FixLese"
rm build/FixLese-arm64 build/FixLese-x86_64
cp Resources/AppIcon.icns "$APP/Contents/Resources/"   # regenerate with: swift scripts/make-icon.swift Resources
cp -R Resources/Fonts "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Fix Lese</string>
  <key>CFBundleDisplayName</key><string>Fix Lese</string>
  <key>CFBundleIdentifier</key><string>com.fixlese.app</string>
  <key>CFBundleExecutable</key><string>FixLese</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>ATSApplicationFontsPath</key><string>Fonts</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.2.1</string>
  <key>CFBundleVersion</key><string>5</string>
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

if [[ "${1:-}" == "--zip" ]]; then
  rm -f build/FixLese.zip
  ditto -c -k --keepParent "$APP" build/FixLese.zip
  echo "Packaged: build/FixLese.zip"
fi
