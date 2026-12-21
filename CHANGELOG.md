# Changelog

## 1.0.1 - 2026-12-21 (Gemini)
- Added Sam's multi-AI workflow and dev-harness SOP files (`AGENTS.md`, `CLAUDE.md`, `VERSION`, `CHANGELOG.md`, `HANDOFF.md`, `ROADMAP.md`).
- Extended `.gitignore` to ignore `.env`, certificates, and provisioning profiles.

## 1.0.0 - 2026-12-21 (Gemini)
- Initial multiplatform SwiftUI + WidgetKit app for macOS, iOS, and iPadOS showing the device's last restart date, time, and elapsed duration using `kern.boottime`.
- Added automatic device detection (`MacBook`, `iMac`, `Mac mini`, `Mac Studio`, `Mac Pro`, `iPhone`, `iPad`) and Lock Screen widget families on iOS/iPadOS.
- Added `build.sh` CLI builder with `_NSExtensionMain` entry-point linkage and `PrivacyInfo.xcprivacy`.
- Built, signed, installed, and verified on Sam's Mac desktop (`/Applications/LastRestart.app`).
