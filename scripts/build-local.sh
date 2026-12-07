#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_dir="${1:-$root/build/local}"
mkdir -p "$build_dir"
build_dir="$(cd "$build_dir" && pwd)"

build_options=(
    -scheme Jitouch
    -configuration Release
    "CLANG_MODULE_CACHE_PATH=$build_dir/ModuleCache.noindex"
    ARCHS=arm64
    MACOSX_DEPLOYMENT_TARGET=12.0
    CODE_SIGNING_ALLOWED=NO
    CODE_SIGNING_REQUIRED=NO
    CODE_SIGN_IDENTITY=
    DEVELOPMENT_TEAM=
    PROVISIONING_PROFILE_SPECIFIER=
)

xcodebuild -project "$root/jitouch/Jitouch/Jitouch.xcodeproj" \
    -derivedDataPath "$build_dir" "${build_options[@]}" \
    PRODUCT_NAME="Jitouch Flow" \
    MARKETING_VERSION=1.0.0 \
    PRODUCT_BUNDLE_IDENTIFIER=com.jitouch.Jitouch.ClassicTest \
    CURRENT_PROJECT_VERSION=282109 \
    build

xcodebuild -project "$root/prefpane/Jitouch.xcodeproj" \
    -derivedDataPath "$build_dir/settings-pane" "${build_options[@]}" \
    EXCLUDED_SOURCE_FILE_NAMES=Jitouch.app \
    build

app="$build_dir/Build/Products/Release/Jitouch Flow.app"
host="$app/Contents/Helpers/Jitouch Settings.app"
pane="$host/Contents/PlugIns/Jitouch.prefPane"
mkdir -p "$host/Contents/MacOS" "$host/Contents/PlugIns" "$host/Contents/Resources"
/usr/bin/ditto "$build_dir/settings-pane/Build/Products/Release/Jitouch.prefPane" "$pane"
cp "$root/jitouch/jitouchicon.icns" "$host/Contents/Resources/"
cat > "$host/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleIdentifier</key><string>com.jitouch.Jitouch.ClassicTest.Settings</string>
<key>CFBundleExecutable</key><string>JitouchSettings</string>
<key>CFBundleName</key><string>Jitouch Flow Settings</string>
<key>CFBundleDisplayName</key><string>Jitouch Flow Settings</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>282109</string>
<key>CFBundleIconFile</key><string>jitouchicon.icns</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST

xcrun clang -arch arm64 -mmacosx-version-min=12.0 -fobjc-arc \
    -framework Cocoa -framework PreferencePanes "$root/prefpane/SettingsHost.m" \
    -o "$host/Contents/MacOS/JitouchSettings"

/usr/bin/codesign --force --sign - "$pane"
/usr/bin/codesign --force --sign - "$host"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --deep --strict "$app"
printf '%s\n' "$app"
