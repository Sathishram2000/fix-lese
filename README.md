<!-- PLACEHOLDER: hero banner. Generate assets/images/hero.png, then replace this comment with:
<p align="center"><img src="assets/images/hero.png" alt="Fix Lese: fix any text on your Mac with one shortcut" width="100%"></p>
-->

<p align="center"><img src="assets/images/logo.png" alt="Fix Lese logo: a black letter F on a white card with a lime sparkle button, on a blue rounded tile" width="128"></p>

<h1 align="center">Fix Lese</h1>

<p align="center">
  <strong>Fix any text, in any Mac app, with one shortcut.</strong><br>
  Select text, press <kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>F</kbd>, pick a fix, and Claude rewrites the text in place.
</p>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-000?logo=apple">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-native-F05138?logo=swift&logoColor=white">
  <img alt="Powered by Claude" src="https://img.shields.io/badge/powered%20by-Claude-D97757">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>

<p align="center">
  <img src="assets/images/fix-popup.png" alt="The Fix Lese popup: a black card previews the selected text above five options: Spell Fix, Formal Fix, Human Fix, Prompt Fix and Short Fix, each with a number key 1 to 5" width="45%">
  <img src="assets/images/api-key.png" alt="The Fix Lese setup window: a field for your Claude API key, stored in the Mac Keychain, with Get a Key and Save buttons" width="51.4%">
</p>

---

## Contents

- [Features](#features)
- [How it works](#how-it-works)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration](#configuration)
- [Privacy](#privacy)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## Features

| Mode | Key | What it does |
|---|:-:|---|
| **Spell Fix** | `1` | Fixes spelling, grammar and punctuation only. Wording and tone stay the same. |
| **Formal Fix** | `2` | Rewrites the text in a polite, professional tone. |
| **Human Fix** | `3` | Makes the text sound natural and warm, as if a person wrote it. |
| **Prompt Fix** | `4` | Turns rough notes into a clear, structured prompt for an AI assistant. |
| **Short Fix** | `5` | Cuts the text to about half the words while keeping every key point. |

- **Works everywhere** you can select text: Mail, Slack, Notes, browsers, code editors.
- **Native and lightweight**: a menu bar app with no window and no Dock icon, written in one Swift file with no dependencies.
- **Clean popup** that previews your selected text, in light and dark mode.
- **Keeps your language**: replies in the same language as the selected text.
- **Secure key storage**: your Claude API key is kept in the macOS Keychain.
- **Starts at login** (can be turned off from the menu).
- **Clipboard-safe**: puts your original clipboard back after pasting.

## How it works

<p align="center">
  <img src="assets/images/workflow.svg" alt="Workflow in four steps: 1 select text in any Mac app, 2 press Control Option F to open the popup, 3 pick a fix by clicking or pressing 1 to 5, 4 the text is replaced with Claude's rewrite" width="100%">
</p>

When you press the shortcut, Fix Lese copies your selection, shows the popup in the center of the screen without taking focus from your app, sends the text and the chosen mode to the Claude API, then pastes the result over your selection.

<details>
<summary><strong>Architecture</strong></summary>
<br>
<p align="center">
  <img src="assets/images/architecture.svg" alt="Architecture: any Mac app triggers the global hotkey; inside Fix Lese.app, CGEvent copies and pastes text, an NSPanel shows the SwiftUI popup, a URLSession client calls the Claude API, the key is stored in the Keychain and SMAppService handles launch at login" width="100%">
</p>

| Component | Built with |
|---|---|
| Global shortcut | Carbon `RegisterEventHotKey` (no permission needed) |
| Copy and paste | `CGEvent` ⌘C / ⌘V (needs Accessibility permission) |
| Popup | Non-activating `NSPanel` hosting SwiftUI |
| API key | Keychain Services |
| Launch at login | `SMAppService.mainApp` |
| AI | Claude Messages API over HTTPS (`URLSession`) |

All of the code lives in [`Sources/main.swift`](Sources/main.swift). The app icon is drawn by [`scripts/make-icon.swift`](scripts/make-icon.swift).
</details>

## Installation

**Requirements:** macOS 14 Sonoma or later (Apple Silicon or Intel) and a Claude API key from [console.anthropic.com](https://console.anthropic.com/settings/keys).

### Option 1: One-line install (recommended)

Open Terminal and run:

```bash
curl -fsSL https://raw.githubusercontent.com/Sathishram2000/fix-lese/main/install.sh | bash
```

This downloads the latest release, installs `Fix Lese.app` in `/Applications` and launches it. You can [read the script](install.sh) before running it.

### Option 2: Download the app

1. Download **`FixLese.zip`** from the [latest release](https://github.com/Sathishram2000/fix-lese/releases/latest).
2. Unzip it and drag **Fix Lese.app** into your **Applications** folder.
3. Open it. The app isn't notarized by Apple, so the first time macOS blocks it: go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.

### Option 3: Build from source

Requires the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/Sathishram2000/fix-lese.git
cd fix-lese
./build.sh --install
```

| Command | Result |
|---|---|
| `./build.sh` | Builds `build/Fix Lese.app` |
| `./build.sh --install` | Builds, installs to `/Applications` and launches |
| `./build.sh --zip` | Builds and packages `build/FixLese.zip` for a release |

### First launch

1. **Enter your Claude API key** in the setup window and click **Save**.
2. **Allow Accessibility** when macOS asks (**System Settings → Privacy & Security → Accessibility → Fix Lese**). Fix Lese needs it to copy your selection and paste the result.
3. Look for the F icon in your menu bar. You're ready.

## Usage

1. Select text in any app.
2. Press <kbd>⌃</kbd> <kbd>⌥</kbd> <kbd>F</kbd> (Control + Option + F).
3. Click a fix or press <kbd>1</kbd>–<kbd>5</kbd>. Press <kbd>Esc</kbd> or click outside to cancel.

Your selection is replaced with the rewritten text.

The menu bar icon also offers **Fix Selection**, **Change API Key…**, **Launch at Login** and **Quit**.

## Configuration

There's no settings screen. To change behaviour, edit [`Sources/main.swift`](Sources/main.swift) and rebuild with `./build.sh --install`.

| To change | Edit |
|---|---|
| The prompt behind each mode | `FixMode.instruction` |
| The shortcut | `kVK_ANSI_F` and `controlKey \| optionKey` in `registerHotKey()` |
| The model and speed | `"model"` and `"effort"` in `Claude.fix` (default: `claude-opus-5-5`, low effort) |

## Privacy

- Selected text is sent **only** to Anthropic's API (`api.anthropic.com`), and **only** when you choose a fix.
- Nothing else is collected, logged or sent anywhere.
- Your API key stays in the Keychain and is used only in the request to Anthropic.

## Troubleshooting

| Problem | Solution |
|---|---|
| The shortcut only beeps | No text was selected, or Accessibility permission isn't granted yet. |
| macOS says the app "can't be opened" | **System Settings → Privacy & Security → Open Anyway**. |
| Accessibility is requested again after an update | The app is ad-hoc signed, so macOS treats each build as new. Remove Fix Lese from the Accessibility list and add it again. |
| "Invalid API key" | Menu bar icon → **Change API Key…** |
| <kbd>⌃</kbd><kbd>⌥</kbd><kbd>F</kbd> does nothing | Another app may already use that shortcut. Change it as described in [Configuration](#configuration). |

## Contributing

Contributions are welcome.

1. Fork the repository and create a branch.
2. Make your change and check that `./build.sh` succeeds.
3. Open a pull request describing what changed and why.

Please keep the project small: one Swift file and no third-party dependencies. For bugs and ideas, [open an issue](https://github.com/Sathishram2000/fix-lese/issues).

**Publishing a release (maintainers):** run `./build.sh --zip`, then attach `build/FixLese.zip` to a new GitHub Release. The one-line installer always downloads the latest release.

## References

- [Claude Messages API](https://docs.anthropic.com/en/api/messages)
- [Anthropic Console: API keys](https://console.anthropic.com/settings/keys)
- Apple docs: [`SMAppService`](https://developer.apple.com/documentation/servicemanagement/smappservice) · [`NSPanel`](https://developer.apple.com/documentation/appkit/nspanel) · [`CGEvent`](https://developer.apple.com/documentation/coregraphics/cgevent) · [Keychain Services](https://developer.apple.com/documentation/security/keychain_services) · [`AXIsProcessTrustedWithOptions`](https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions)

## License

The bundled [Urbanist](https://github.com/coreyhu/Urbanist) font is under the [SIL Open Font License 1.1](Resources/Fonts/Urbanist-LICENSE.txt).

Released under the [MIT License](LICENSE). © 2026 Sathish Ramasamy
