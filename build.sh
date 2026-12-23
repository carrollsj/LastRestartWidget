#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"
ARCH="$(uname -m)"
TARGET="${ARCH}-apple-macos14.0"

BUILD_DIR="${ROOT_DIR}/build"
APP_BUNDLE="${BUILD_DIR}/LastRestart.app"
APP_CONTENTS="${APP_BUNDLE}/Contents"
APP_MACOS="${APP_CONTENTS}/MacOS"
APP_RESOURCES="${APP_CONTENTS}/Resources"
WIDGET_BUNDLE="${APP_CONTENTS}/PlugIns/LastRestartWidgetExtension.appex"
WIDGET_CONTENTS="${WIDGET_BUNDLE}/Contents"
WIDGET_MACOS="${WIDGET_CONTENTS}/MacOS"
WIDGET_RESOURCES="${WIDGET_CONTENTS}/Resources"

rm -rf "${APP_BUNDLE}"
mkdir -p "${APP_MACOS}" "${APP_RESOURCES}" "${WIDGET_MACOS}" "${WIDGET_RESOURCES}"

echo "Compiling LastRestart host app (${TARGET})..."
xcrun swiftc \
  -O \
  -target "${TARGET}" \
  -sdk "${SDK_PATH}" \
  -parse-as-library \
  -framework SwiftUI \
  -framework WidgetKit \
  "${ROOT_DIR}/Shared/BootTime.swift" \
  "${ROOT_DIR}/Shared/DeviceInfo.swift" \
  "${ROOT_DIR}/LastRestartApp/LastRestartApp.swift" \
  -o "${APP_MACOS}/LastRestart"

echo "Compiling LastRestartWidgetExtension (${TARGET})..."
xcrun swiftc \
  -O \
  -target "${TARGET}" \
  -sdk "${SDK_PATH}" \
  -parse-as-library \
  -application-extension \
  -Xlinker -e -Xlinker _NSExtensionMain \
  -Xlinker -needed_framework -Xlinker AppKit \
  -framework Foundation \
  -framework SwiftUI \
  -framework WidgetKit \
  "${ROOT_DIR}/Shared/BootTime.swift" \
  "${ROOT_DIR}/Shared/DeviceInfo.swift" \
  "${ROOT_DIR}/LastRestartWidgetExtension/LastRestartWidget.swift" \
  -o "${WIDGET_MACOS}/LastRestartWidgetExtension"

cp "${ROOT_DIR}/Shared/PrivacyInfo.xcprivacy" "${APP_RESOURCES}/PrivacyInfo.xcprivacy"
cp "${ROOT_DIR}/Shared/PrivacyInfo.xcprivacy" "${WIDGET_RESOURCES}/PrivacyInfo.xcprivacy"

printf 'APPL????' > "${APP_CONTENTS}/PkgInfo"

cat > "${APP_CONTENTS}/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleDisplayName</key>
	<string>Last Restart</string>
	<key>CFBundleExecutable</key>
	<string>LastRestart</string>
	<key>CFBundleIdentifier</key>
	<string>com.local.LastRestart</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>LastRestart</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0.1</string>
	<key>CFBundleSupportedPlatforms</key>
	<array>
		<string>MacOSX</string>
	</array>
	<key>CFBundleVersion</key>
	<string>2</string>
	<key>LSMinimumSystemVersion</key>
	<string>14.0</string>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
EOF

cat > "${WIDGET_CONTENTS}/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleDisplayName</key>
	<string>Last Restart</string>
	<key>CFBundleExecutable</key>
	<string>LastRestartWidgetExtension</string>
	<key>CFBundleIdentifier</key>
	<string>com.local.LastRestart.Widget</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>LastRestartWidgetExtension</string>
	<key>CFBundlePackageType</key>
	<string>XPC!</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0.1</string>
	<key>CFBundleSupportedPlatforms</key>
	<array>
		<string>MacOSX</string>
	</array>
	<key>CFBundleVersion</key>
	<string>2</string>
	<key>DTPlatformName</key>
	<string>macosx</string>
	<key>LSMinimumSystemVersion</key>
	<string>14.0</string>
	<key>NSExtension</key>
	<dict>
		<key>NSExtensionPointIdentifier</key>
		<string>com.apple.widgetkit-extension</string>
	</dict>
</dict>
</plist>
EOF

echo "Signing widget extension and host app..."
codesign --force --sign - \
  --entitlements "${ROOT_DIR}/LastRestartWidgetExtension/LastRestartWidgetExtension.entitlements" \
  --options runtime \
  "${WIDGET_BUNDLE}"

codesign --force --sign - \
  --entitlements "${ROOT_DIR}/LastRestartApp/LastRestartApp.entitlements" \
  --options runtime \
  "${APP_BUNDLE}"

echo "Verifying code signature..."
codesign --verify --deep --strict --verbose=2 "${APP_BUNDLE}"

if [[ "${1:-}" == "--check-ios" ]]; then
  IOS_SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
  echo "Verifying iOS/iPadOS compilation (arm64-apple-ios17.0)..."
  xcrun swiftc \
    -typecheck \
    -target arm64-apple-ios17.0 \
    -sdk "${IOS_SDK}" \
    -parse-as-library \
    "${ROOT_DIR}/Shared/BootTime.swift" \
    "${ROOT_DIR}/Shared/DeviceInfo.swift" \
    "${ROOT_DIR}/LastRestartApp/LastRestartApp.swift"

  xcrun swiftc \
    -typecheck \
    -target arm64-apple-ios17.0 \
    -sdk "${IOS_SDK}" \
    -parse-as-library \
    -application-extension \
    "${ROOT_DIR}/Shared/BootTime.swift" \
    "${ROOT_DIR}/Shared/DeviceInfo.swift" \
    "${ROOT_DIR}/LastRestartWidgetExtension/LastRestartWidget.swift"
  echo "iOS/iPadOS typecheck passed."
fi

echo "Built successfully: ${APP_BUNDLE}"
