# Handoff

## Repository standards rollout — 2026-12-23
- **AI / machine:** ChatGPT Codex / MacBook Pro Travel
- **Branch:** codex/repository-standards
- **Changes:** Adopt shared policy revision 2026-12-23, add pull request template, monthly Actions dependency updates, and project-appropriate CI.
- **Validation:** Inspect this pull request's Repository validation result. No physical-device or personal-data testing is claimed. Previous implementation notes below remain historical evidence.
- **Next action:** Resolve any reported CI baseline failures; merge only after the relevant checks pass. Private-repository branch enforcement depends on GitHub plan support.
- **Push status:** Committed to the task branch; PR/merge status establishes adoption into main.


## iPhone deployment preparation, Dec 23, 2026 (ChatGPT)

- Branch: `codex/iphone-install`; implementation commit: the commit containing this entry.
- Machine: MacBook Pro Home. Read AI Hub and current dev-harness policy; cloned accepted main `6e0ad8c`. PR #1 remains open and was not merged.
- Installed Xcode 27.3 from Apple's App Store. Sam accepted its license, installed components and signed in to his Apple Account. An Apple Development certificate was created. No app source changes were required for compilation.
- Added a complete unsigned Release iPhone build to CI and documented build/signing setup. Account-specific signing team selection is deliberately supplied locally rather than committed into the public project.
- Checks: `zsh build.sh` passed with Xcode selected; full unsigned Debug and Release iPhone builds passed, including the embedded widget; plist validation and `git diff --check` passed. The earlier CommandLineTools-only build lacked SwiftUIMacros and failed; full Xcode resolved that toolchain issue.
- Deployment is unfinished: signed Release build is paused at macOS keychain approval for codesign. Sam must enter his Mac login password in that protected prompt. The connected iPhone has Developer Mode enabled, but was locked, preventing the developer disk image from mounting. Unlock the phone before continuing.
- Next: finish signing using Sam's selected team for both targets, install `build/ios/Build/Products/Release-iphoneos/LastRestart.app` with devicectl, launch once, add Last Restart in the widget gallery and verify the displayed restart time on the physical phone. Widget placement and post-restart refresh remain unverified. Do not claim installation completed.


## iPhone installation completed, Dec 23, 2026 (ChatGPT)

- Branch: `codex/iphone-install`; implementation commit: the commit containing this entry. Machine: MacBook Pro Home.
- Sam approved the keychain prompt and unlocked his iPhone. The signed Release build succeeded for host and widget.
- `devicectl device install app` successfully installed `com.local.LastRestart` version 1.0 (build 1) on the connected iPhone 16 Pro. `devicectl device process launch` successfully launched it; the installed-app query confirmed its version.
- Widget extension is embedded in the installed app. Physical Home Screen placement and displayed restart timestamp still need visual confirmation. iPhone Mirroring is locked behind Mac authentication; no automated placement was performed. Sam can add Last Restart through the iPhone Home Screen widget gallery.
- No app source changes were needed. iOS CI and README improvements remain in PR #4. No merge claimed. Code signature/build checks and actual app installation/launch succeeded; post-restart widget refresh has not been tested.


## Simple app icon, Dec 23, 2026 (ChatGPT)

- Branch: `codex/iphone-install`; implementation commit: the commit containing this entry. Machine: MacBook Pro Home.
- Added original geometric artwork: a thick white restart arrow on solid blue, no text or fine detail. Source renderer: `tools/render-app-icon.swift`; generated assets: `LastRestartApp/Assets.xcassets/AppIcon.appiconset`. No SF Symbols artwork is used in the app icon.
- Connected the asset catalog to the host target and selected AppIcon. Includes opaque 1024px iOS artwork and standard Mac sizes for Xcode builds. Existing manual Mac build script does not compile the catalog; this session targets the iPhone installation.
- Set host and widget bundle versions to 1.0.1 (build 2). Full signed Release iPhone build passed; compiled Info.plist includes AppIcon; source PNG verified 1024x1024 with no alpha. Successfully installed the update on the connected iPhone 16 Pro. Artwork preview inspected at full size; physical Home Screen appearance and widget refresh still require user confirmation.
- Update retains app identity `com.local.LastRestart`, so this is an in-place update. PR #4 includes icon, deployment documentation, and iPhone CI changes; no merge claimed.


## Official release approval, Dec 23, 2026 (ChatGPT)

- Sam approved the icon and asked to make this the official GitHub version and update Notion. He also authorized public sharing; the repository was verified already public.
- Release version: 1.0.1 (build 2). Added VERSION, CHANGELOG.md and ROADMAP.md; aligned manual Mac bundle version metadata and ignored local signing files. Earlier SOP PR #1 remains separate; do not merge its older AGENTS.md or handoff over current policy.
- Branch: `codex/iphone-install`; implementation commit: the commit containing this entry. Machine: MacBook Pro Home.
- Validation: signed iPhone Release build, installation and launch succeeded in the preceding entry; latest release checks are reported by PR #4. Physical post-restart widget refresh remains untested.
- Release process: merge PR #4 after its relevant validation passes, tag v1.0.1 on accepted main, publish source release notes and update Notion's status table with the merge commit. GitHub release state and Notion status establish completion of these final operations.
- Public source code does not provide an installable App Store or TestFlight distribution for friends' iPhones. No signing key, provisioning profile or device-specific package is published.
