#!/bin/bash
# Fix Lese installer: downloads the latest release and installs it to /Applications.
# Usage: curl -fsSL https://raw.githubusercontent.com/Sathishram2000/fix-lese/main/install.sh | bash
set -euo pipefail

URL="https://github.com/Sathishram2000/fix-lese/releases/latest/download/FixLese.zip"
APP="/Applications/Fix Lese.app"

[[ "$(uname)" == "Darwin" ]] || { echo "Fix Lese runs on macOS only." >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Fix Lese…"
curl -fL --progress-bar "$URL" -o "$TMP/FixLese.zip"

echo "Installing to /Applications…"
pkill -x FixLese 2>/dev/null || true
rm -rf "$APP"
ditto -x -k "$TMP/FixLese.zip" /Applications

open "$APP"
echo "Done. Look for the wand icon in your menu bar, then select text and press Control+Option+F."
