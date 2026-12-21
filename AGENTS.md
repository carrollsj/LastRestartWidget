# LastRestartWidget — instructions for every AI

This file is the single source of truth for any AI working in this repo (Claude, ChatGPT/Codex, Muse, Gemini, Grok, or anything else).
Tool-specific files such as `CLAUDE.md` only point back here.

## What this project is
A minimal native Apple multiplatform SwiftUI + WidgetKit app (macOS, iOS, and iPadOS) that shows the exact date, local time, and elapsed duration since the current device last restarted.

## Ground rules
- Read Sam's Notion page **AI Hub: start here** (`https://app.notion.com/p/42416113396181ac85d3fad0fd7c148f`) and this app's Notion page **Last Restart Widget** (`https://app.notion.com/p/43d16113396181a197acf5ad5e5cf626`) before planning or changing code. If Notion and GitHub ever disagree, GitHub wins; fix the Notion status box.
- **Work from `ROADMAP.md`:** do the first unchecked item under "Next up" unless Sam asks for something else. Check it off (`- [x]`) and move it to "Done" when it is finished and tested.
- GitHub (`origin`, `carrollsj/LastRestartWidget`) holds the master copy. Start by running `~/Developer/sync` (or `git pull` on `main`), check other AIs' open branches and pull requests, and read `VERSION`, the top of `CHANGELOG.md`, `HANDOFF.md`, and `ROADMAP.md`.
- Work on your own branch named for your AI and the change (`claude/<topic>`, `codex/<topic>`, `muse/<topic>`, `chatgpt/<topic>`, `gemini/<topic>`, `grok/<topic>`). Never commit straight to `main`.
- Open a pull request explaining the change in plain words. Merging into `main`, publishing releases, deleting branches/repos, or making the repo public require Sam's approval.
- Never commit secrets (`.env`, API keys, certificates, provisioning profiles, passwords) or build output (`build/`, `DerivedData/`). `.gitignore` covers the usual ones.
- Keep code changes small and focused, and explain *why* in commit messages.

## Every commit message ends with these two lines
```
AI: <your name and model, e.g. Claude Opus 5.5 / ChatGPT Codex / Gemini / Muse>
Machine: <output of `scutil --get ComputerName`>
```
Sam uses these to see which AI and which Mac made each change.

## Before you finish a session
1. If `main` or the deliverable changed, raise `VERSION` (`1.0.0` -> `1.1.0` for features, `1.0.0` -> `1.0.1` for fixes/docs) and add a dated, signed line to `CHANGELOG.md`.
2. Update `HANDOFF.md` (overwrite the "Latest session" section) so the next AI or Mac can pick up cold.
3. Commit with the `AI:` and `Machine:` trailer lines, push your branch, and open or update a pull request.
4. Update the status box on the **Last Restart Widget** Notion page (`https://app.notion.com/p/43d16113396181a197acf5ad5e5cf626`) with version, last commit link, your name, the date, and open branch/PR.

## How to build and run
- **macOS fast CLI build (and iOS/iPadOS typecheck):**
  ```zsh
  ./build.sh
  ./build.sh --check-ios
  ```
- **Install and register on macOS:**
  ```zsh
  ditto build/LastRestart.app /Applications/LastRestart.app
  open /Applications/LastRestart.app
  ```
  Then right-click the Mac desktop -> **Edit Widgets…** -> search **Last Restart**.
- **iPhone / iPad:** Open `LastRestart.xcodeproj` in Xcode, pick Sam's Apple ID under **Signing & Capabilities -> Team** for both `LastRestart` and `LastRestartWidgetExtension`, select the connected iPhone or iPad, and press **Run**.

## Project-specific notes
- **Boot time API (`Shared/BootTime.swift`):** Uses `sysctl([CTL_KERN, KERN_BOOTTIME], ...)` across macOS, iOS, and iPadOS. This works inside the App Sandbox on all Apple platforms (unlike system log files, which iOS/iPadOS sandboxing restricts) and stays accurate across sleep/wake cycles (unlike `ProcessInfo.systemUptime`).
- **Device identity (`Shared/DeviceInfo.swift`):** Reads `hw.model` on macOS and `hw.machine` (plus `SIMULATOR_MODEL_IDENTIFIER` on Simulator) on iOS/iPadOS so the app and widget adapt icons, labels, and setup instructions per device without requiring `@MainActor` UIKit calls.
- **Critical macOS CLI linker flag (`build.sh`):** When compiling the WidgetKit `.appex` directly with `swiftc` instead of Xcode, you MUST pass `-Xlinker -e -Xlinker _NSExtensionMain` and link `AppKit`. Without `_NSExtensionMain`, `ExtensionFoundation` traps with `SIGTRAP` in `_EXRunningExtension._shared` and `chronod` hides the widget from the gallery.
- **Privacy manifest (`Shared/PrivacyInfo.xcprivacy`):** Declares `NSPrivacyAccessedAPICategorySystemBootTime` (`35F9.1`) for App Store / TestFlight compliance.
- **Entitlements:** `LastRestart.xcodeproj` scopes App Sandbox entitlements to `sdk=macosx*` only; do not apply `com.apple.security.app-sandbox` to iOS/iPadOS builds.
