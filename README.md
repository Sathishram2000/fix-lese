# Fix Lese

**Fix any text, in any Mac app, with one shortcut.**
Select text → press **⌃⌥F** → pick a fix → your text is replaced in place, rewritten by Claude.

<p align="center">
  <img src="docs/popup.png" alt="Fix Lese popup with Spell Fix, Formal Fix, Human Fix and Prompt Fix" width="420">
</p>

Fix Lese is a tiny, native macOS menu bar app. There's no main window, no Dock icon and no Electron. It's one Swift file that uses only Apple's built-in frameworks.

## Features

| Mode | Press | What it does |
|---|---|---|
| **Spell Fix** | `1` | Fixes spelling, grammar and punctuation only. Wording and tone stay the same. |
| **Formal Fix** | `2` | Rewrites in a polite, professional tone. |
| **Human Fix** | `3` | Makes it sound natural and warm, like a real person wrote it. |
| **Prompt Fix** | `4` | Turns rough notes into a clear, well-structured prompt for an AI assistant. |

- Works everywhere you can select text: Mail, Slack, Notes, browsers, VS Code and more.
- Native popup with the macOS 26+ Liquid Glass look (frosted glass on older versions).
- Replies in the same language as your text.
- Your API key is stored in the macOS **Keychain**.
- Starts automatically at login (you can turn this off in the menu).
- Puts your original clipboard back after it pastes.

## Requirements

- macOS 14 Sonoma or later (Apple Silicon or Intel)
- A Claude API key: [console.anthropic.com/settings/keys](https://console.anthropic.com/settings/keys)
- Xcode Command Line Tools to build (`xcode-select --install`)

## Install

```bash
git clone https://github.com/Sathishram2000/fix-lese.git
cd fix-lese
./build.sh --install
```

This builds `Fix Lese.app`, copies it to `/Applications` and launches it. To only build, run `./build.sh`; the app is written to `build/Fix Lese.app`.

### First launch

1. **Paste your Claude API key** into the setup window and click Save.
2. **Allow Accessibility** when macOS asks (System Settings → Privacy & Security → Accessibility → Fix Lese). Fix Lese needs it to copy your selection and paste the result back.
3. Look for the ✨ wand icon in your menu bar.

## Usage

1. Select some text in any app.
2. Press **⌃⌥F** (Control + Option + F).
3. Click a fix or press **1–4**. Press **Esc** or click outside to cancel.

The selected text is replaced with the rewritten version.

Menu bar options: **Fix Selection**, **Change API Key…**, **Launch at Login**, **Quit**.

## How it works

```
⌃⌥F (global hotkey)
  → send ⌘C to the frontmost app, read the selection from the clipboard
  → show a non-activating popup next to the mouse (focus stays in your app)
  → POST the text + chosen mode to the Claude Messages API
  → put the result on the clipboard, send ⌘V, restore the old clipboard
```

| Part | Built with |
|---|---|
| Global shortcut | Carbon `RegisterEventHotKey` (no extra permission needed) |
| Copy / paste | `CGEvent` key events (needs Accessibility) |
| Popup | `NSPanel` (`.nonactivatingPanel`) hosting SwiftUI, `glassEffect` |
| API key storage | Keychain (`SecItemAdd` / `SecItemCopyMatching`) |
| Launch at login | `SMAppService.mainApp` |
| AI | Claude Messages API over raw HTTPS (`URLSession`) |

All of the code is in [`Sources/main.swift`](Sources/main.swift).

## Customize

Everything is in `Sources/main.swift`:

- **Prompts:** edit `FixMode.instruction`.
- **Shortcut:** change `kVK_ANSI_F` and `controlKey | optionKey` in `registerHotKey()`.
- **Model / speed:** change `"model"` and `"effort"` in `Claude.fix`. It defaults to `claude-opus-5-5` at low effort.

Then run `./build.sh --install` again.

## Privacy

The selected text is sent only to Anthropic's API (`api.anthropic.com`), and only when you choose a fix. Nothing else is collected, logged or sent anywhere. Your API key never leaves your Keychain except in the request header to Anthropic.

## Troubleshooting

- **The shortcut only beeps:** no text was selected, or Accessibility isn't granted yet.
- **Accessibility keeps asking after a rebuild:** the app is ad-hoc signed, so macOS treats each build as a new app. Remove Fix Lese from the Accessibility list and add it again.
- **"Invalid API key":** use the menu → **Change API Key…**.
- **⌃⌥F does nothing at all:** another app may already use that shortcut. Change it as shown in [Customize](#customize).

## References

- [Claude Messages API](https://docs.anthropic.com/en/api/messages): the API Fix Lese calls
- [Anthropic Console: API keys](https://console.anthropic.com/settings/keys)
- [`SMAppService`](https://developer.apple.com/documentation/servicemanagement/smappservice): launch at login
- [`NSPanel`](https://developer.apple.com/documentation/appkit/nspanel): floating, non-activating popup
- [`glassEffect(_:in:)`](https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)): Liquid Glass in SwiftUI
- [`CGEvent`](https://developer.apple.com/documentation/coregraphics/cgevent): sending ⌘C / ⌘V
- [Keychain Services](https://developer.apple.com/documentation/security/keychain_services): storing the API key
- [`AXIsProcessTrustedWithOptions`](https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions): Accessibility permission

## Contributing

Issues and pull requests are welcome. Keep it small: one file, no dependencies.

## License

[MIT](LICENSE) © 2026 Sathish Ramasamy
