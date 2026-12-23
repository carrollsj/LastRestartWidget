# Changelog

## 1.0.1, Dec 23, 2026 (ChatGPT)

- Add a bold white restart arrow on blue as the app icon, with original geometric artwork and a reproducible renderer.
- Package the icon in the Xcode asset catalog; set host and widget to version 1.0.1, build 2.
- Add a complete unsigned iPhone build to CI and document signing and installation.
- Build, sign, install and launch the app with its embedded widget on Sam's iPhone 16 Pro.
- Known validation gaps: post-restart widget refresh and iPad installation have not been tested. The manual Mac build script does not compile the new icon catalog; Xcode builds do.

## 1.0.0, Dec 21, 2026 (Gemini)

- Initial shared SwiftUI and WidgetKit app for macOS, iOS and iPadOS, with device identification, restart date and elapsed time, and a privacy manifest.
- Install and verify the Mac app and widget on MacBook Pro Work, as recorded in the original project notes.
