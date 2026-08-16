#!/bin/zsh
set -euo pipefail

BASE_DIR="${0:A:h}"
APP="$BASE_DIR/Light Capture.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
VERSION="$(tr -d '[:space:]' < "$BASE_DIR/VERSION")"

cd "$BASE_DIR"
swift build -c release --disable-sandbox

mkdir -p "$MACOS" "$RESOURCES"
cp ".build/release/LightCaptureApp" "$MACOS/LightCaptureApp"
cp "$BASE_DIR/Assets/AppIcon.icns" "$RESOURCES/AppIcon.icns"

/usr/libexec/PlistBuddy -c "Clear dict" "$CONTENTS/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleName string Light Capture" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string Light Capture" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string local.blackmamba.light-capture" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleExecutable string LightCaptureApp" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $VERSION" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleVersion string $VERSION" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundlePackageType string APPL" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :LSMinimumSystemVersion string 15.0" "$CONTENTS/Info.plist"
/usr/libexec/PlistBuddy -c "Add :NSMicrophoneUsageDescription string Light Capture necesita el micrófono para incluir audio en tus grabaciones." "$CONTENTS/Info.plist"

codesign --force --deep --sign - "$APP"
print "App creada en: $APP"
