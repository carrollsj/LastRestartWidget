# Last Restart (macOS, iOS & iPadOS Widget)

A minimal native Apple multiplatform SwiftUI + WidgetKit app that displays the exact date and time **the device it is installed on** last restarted—whether that's a MacBook, desktop Mac, iPhone, or iPad.

## How It Works

- **Boot Time (`Shared/BootTime.swift`)**: All Apple platforms (macOS, iOS, and iPadOS) share the Darwin/XNU kernel and expose `kern.boottime` via `sysctl([CTL_KERN, KERN_BOOTTIME], ...)`. This works inside the App Sandbox on every Apple device (unlike system log files, which iOS/iPadOS sandboxing restricts) and stays accurate across sleep/wake cycles.
- **Device Identification (`Shared/DeviceInfo.swift`)**: Detects whether the app is running on a MacBook, iMac, Mac mini, Mac Studio, Mac Pro, iPhone, or iPad (`hw.model` on macOS, `hw.machine` on iOS/iPadOS) to show the right device icon, label, and widget setup instructions.
- **Widgets (`LastRestartWidgetExtension/LastRestartWidget.swift`)**:
  - **macOS**: Small & Medium desktop / Notification Center widgets.
  - **iOS & iPadOS**: Small & Medium Home Screen widgets, plus Rectangular & Inline Lock Screen widgets.
- **Privacy Manifest (`Shared/PrivacyInfo.xcprivacy`)**: Declares `NSPrivacyAccessedAPICategorySystemBootTime` (`35F9.1`) for App Store / TestFlight compliance.

## Install on macOS

1. Build (or use the already-built `build/LastRestart.app`):
   ```zsh
   ./build.sh
   ```
   (Run `./build.sh --check-ios` to also verify the iOS/iPadOS build from the command line.)
2. Copy to `/Applications` and launch once to register the widget:
   ```zsh
   cp -R build/LastRestart.app /Applications/
   open /Applications/LastRestart.app
   ```
3. Right-click your desktop → **Edit Widgets…** → search **Last Restart**.

## Install on iPhone or iPad

1. Open `LastRestart.xcodeproj` in Xcode.
2. Select both the **LastRestart** and **LastRestartWidgetExtension** targets → **Signing & Capabilities** → choose your Apple ID under **Team** (and customize the bundle IDs if needed, keeping the widget ID prefixed by the app ID).
3. Plug in your iPhone or iPad, pick it as the run destination, and press **Run (⌘R)**.
4. Touch and hold your Home Screen or Lock Screen → **Edit → Add Widget** → search **Last Restart**.

### Verify the iPhone build before signing

With full Xcode and its iOS platform installed, build the app and embedded widget together:

```zsh
xcodebuild -project LastRestart.xcodeproj -scheme LastRestart -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build/ios CODE_SIGNING_ALLOWED=NO build
```

This check also runs in GitHub Actions. It does not verify signing, installation, widget placement, or refresh behavior on a physical iPhone.

For device installation, sign in under Xcode Settings → Apple Accounts, select your team for both targets, and enable Developer Mode on the paired phone. macOS may ask permission for `codesign` to use the development key in your login keychain. Enter the Mac login password directly in that system prompt. Open the installed app once before adding its widget. WidgetKit controls refresh timing, so the displayed elapsed time can update later than the clock.

Dec 23, 2026 (ChatGPT): Added the complete unsigned iPhone build check and signing setup notes.
