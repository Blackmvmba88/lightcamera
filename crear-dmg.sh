#!/bin/zsh
set -euo pipefail

BASE_DIR="${0:A:h}"
VERSION="$(tr -d '[:space:]' < "$BASE_DIR/VERSION")"
APP="$BASE_DIR/Light Capture.app"
DIST="$BASE_DIR/dist"
DMG="$DIST/Light-Capture-$VERSION.dmg"
STAGING="$(mktemp -d /private/tmp/light-capture-dmg.XXXXXX)"

cleanup() {
  rm -rf "$STAGING"
}
trap cleanup EXIT

"$BASE_DIR/construir-app.sh"
mkdir -p "$DIST"
cp -R "$APP" "$STAGING/Light Capture.app"
ln -s /Applications "$STAGING/Applications"

hdiutil create \
  -volname "Light Capture $VERSION" \
  -srcfolder "$STAGING" \
  -ov \
  -format UDZO \
  "$DMG"

print "DMG creado en: $DMG"
shasum -a 256 "$DMG"
