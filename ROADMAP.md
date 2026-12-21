# LastRestartWidget roadmap

**Stage:** 🚀 Working on Mac (ready for iOS/iPadOS deploy)
**What it is:** A minimal native Apple widget (macOS, iOS, iPadOS) that shows the exact date, time, and elapsed duration since the current device last restarted.

## Finish line
Sam has the Last Restart widget running reliably on his Mac desktop (and optionally his iPhone and iPad) with zero maintenance, accurate across sleep/wake and reboots.

## Next up (work top to bottom; check items off as they're done)
- [ ] Merge `gemini/add-dev-harness-sops` into `main` after Sam's approval
- [ ] Deploy and test on Sam's iPhone and iPad via Xcode (requires Apple ID team selection in Signing & Capabilities)
- [ ] Verify the Mac widget automatically updates to the new timestamp after the next real laptop reboot

## Later (after the finish line)
- Optional custom app icon (`Assets.xcassets`) instead of the default macOS app icon
- Optional color accent / theme options for the widget
- Optional iCloud/CloudKit dashboard view if Sam ever wants to see all of his Apple devices' last restart times from one device

## Done
- [x] Build shared `kern.boottime` reader (`Shared/BootTime.swift`) accurate across sleep/wake on macOS, iOS, and iPadOS
- [x] Add automatic device identification (`Shared/DeviceInfo.swift`) for MacBook, desktop Macs, iPhone, and iPad
- [x] Build Small and Medium widgets for macOS plus Home Screen and Lock Screen widgets for iOS/iPadOS
- [x] Fix macOS CLI WidgetKit extension entry point (`-Xlinker -e -Xlinker _NSExtensionMain`) so `chronod` loads the widget cleanly
- [x] Add `PrivacyInfo.xcprivacy` boot-time API declaration (`35F9.1`)
- [x] Install `/Applications/LastRestart.app` on MacBook Pro Work and confirm widget works on Sam's desktop
- [x] Push private repo to `carrollsj/LastRestartWidget` and log project in Sam's Notion AI Hub
