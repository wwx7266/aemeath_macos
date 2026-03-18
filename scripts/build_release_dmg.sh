#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_PATH="$ROOT_DIR/AmeathMacOS.xcodeproj"
SCHEME="AmeathMacOS"
CONFIGURATION="Release"
BUILD_DIR="$ROOT_DIR/release/build"
STAGING_DIR="$ROOT_DIR/release/staging"
OUTPUT_DIR="$ROOT_DIR/release"
APP_NAME="AmeathMacOS.app"
DMG_NAME="AmeathMacOS.dmg"
VOLUME_NAME="AmeathMacOS"

rm -rf "$BUILD_DIR" "$STAGING_DIR"
mkdir -p "$BUILD_DIR" "$STAGING_DIR" "$OUTPUT_DIR"

xcodebuild \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$BUILD_DIR/DerivedData" \
  build

APP_PATH="$(find "$BUILD_DIR/DerivedData/Build/Products/$CONFIGURATION" -maxdepth 1 -name "$APP_NAME" -print -quit)"

if [[ -z "$APP_PATH" ]]; then
  echo "error: built app not found at expected location" >&2
  exit 1
fi

cp -R "$APP_PATH" "$STAGING_DIR/$APP_NAME"
ln -s /Applications "$STAGING_DIR/Applications"

rm -f "$OUTPUT_DIR/$DMG_NAME"
hdiutil create \
  -volname "$VOLUME_NAME" \
  -srcfolder "$STAGING_DIR" \
  -ov \
  -format UDZO \
  "$OUTPUT_DIR/$DMG_NAME"

echo "DMG created at: $OUTPUT_DIR/$DMG_NAME"
