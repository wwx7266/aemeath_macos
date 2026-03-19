#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")/.."

./scripts/build_app.sh

STAGE_DIR="$(mktemp -d /tmp/ameath-dmg.XXXXXX)"
DMG_PATH="dist/Ameath.dmg"

cleanup() {
  rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

cp -R "dist/Ameath.app" "$STAGE_DIR/"
ln -s /Applications "$STAGE_DIR/Applications"

rm -f "$DMG_PATH"
hdiutil create \
  -volname "Ameath" \
  -srcfolder "$STAGE_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH" >/dev/null

echo "Built: $DMG_PATH"
