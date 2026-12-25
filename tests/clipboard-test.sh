#!/bin/bash
# Checks that clipboard snapshot/restore keeps every item and type (text, rich text, images).
# Usage: ./tests/clipboard-test.sh   (uses a private pasteboard, never touches your real clipboard)
set -euo pipefail
cd "$(dirname "$0")/.."
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

sed '/^MainActor.assumeIsolated {/,$d' Sources/main.swift > "$TMP/App.swift" # app code without its entry point
cat > "$TMP/main.swift" <<'EOF'
import AppKit
let pb = NSPasteboard(name: .init("FixLeseTest-\(getpid())"))
defer { pb.releaseGlobally() }

// Original clipboard: an image + plain/rich text in one item, and a second text item.
let a = NSPasteboardItem()
let png = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2, pixelsHigh: 2, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    .representation(using: .png, properties: [:])!
a.setData(png, forType: .png)
a.setString("hello", forType: .string)
a.setData(Data("{\\rtf1 hello}".utf8), forType: .rtf)
let b = NSPasteboardItem(); b.setString("second", forType: .string)
pb.clearContents(); pb.writeObjects([a, b])

let snap = pb.snapshot()
pb.clearContents(); pb.setString("selected text", forType: .string) // what ⌘C / the fix leaves behind
pb.restore(snap)

let items = pb.pasteboardItems ?? []
assert(items.count == 2, "item count")
assert(items[0].data(forType: .png) == png, "image lost")
assert(items[0].string(forType: .string) == "hello", "text lost")
assert(items[0].data(forType: .rtf) == Data("{\\rtf1 hello}".utf8), "rich text lost")
assert(items[1].string(forType: .string) == "second", "second item lost")

// An empty clipboard must come back empty.
pb.clearContents(); let empty = pb.snapshot()
pb.setString("x", forType: .string); pb.restore(empty)
assert((pb.pasteboardItems ?? []).isEmpty, "empty clipboard not restored")
print("clipboard test passed")
EOF
swiftc -swift-version 5 "$TMP/App.swift" "$TMP/main.swift" -o "$TMP/test" && "$TMP/test"
