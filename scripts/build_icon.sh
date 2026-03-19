#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")/.."

SOURCE_IMAGE="resources/gifs/tray_icon.png"
ICONSET_DIR="build/Ameath.iconset"
OUTPUT_DIR="resources/icons"
OUTPUT_ICON="$OUTPUT_DIR/Ameath.icns"
TIFF_STACK="build/Ameath.iconset.tiff"

rm -rf "$ICONSET_DIR" "$TIFF_STACK"
mkdir -p "$ICONSET_DIR" "$OUTPUT_DIR"

sips -z 16 16     "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_16x16.png" >/dev/null
sips -z 32 32     "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_16x16@2x.png" >/dev/null
sips -z 32 32     "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_32x32.png" >/dev/null
sips -z 64 64     "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_32x32@2x.png" >/dev/null
sips -z 128 128   "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_128x128.png" >/dev/null
sips -z 256 256   "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_128x128@2x.png" >/dev/null
sips -z 256 256   "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_256x256.png" >/dev/null
sips -z 512 512   "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_256x256@2x.png" >/dev/null
sips -z 512 512   "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_512x512.png" >/dev/null
sips -z 1024 1024 "$SOURCE_IMAGE" --out "$ICONSET_DIR/icon_512x512@2x.png" >/dev/null

for f in "$ICONSET_DIR"/*.png; do
  sips -s format tiff "$f" --out "${f%.png}.tiff" >/dev/null
done

tiffutil -cat "$ICONSET_DIR"/*.tiff -out "$TIFF_STACK" >/dev/null
tiff2icns "$TIFF_STACK" "$OUTPUT_ICON" >/dev/null
echo "Built: $OUTPUT_ICON"
