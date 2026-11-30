#!/bin/zsh
# Builds build/not-eepy.app: compiles a release binary, renders the mascot
# icons from Design/, writes Info.plist, and ad-hoc signs the bundle.
# Needs Xcode (or the Command Line Tools) and rsvg-convert (brew install librsvg).
set -euo pipefail

ROOT=${0:A:h:h}
APP="$ROOT/build/not-eepy.app"
CONTENTS="$APP/Contents"
RESOURCES="$CONTENTS/Resources"
VERSION=${VERSION:-1.0.0}

command -v rsvg-convert >/dev/null || { echo "rsvg-convert not found: brew install librsvg" >&2; exit 1; }

cd "$ROOT"
swift build -c release --product NotEepy
BINARY="$(swift build -c release --show-bin-path)/NotEepy"

rm -rf "$APP"
mkdir -p "$CONTENTS/MacOS" "$RESOURCES"
cp "$BINARY" "$CONTENTS/MacOS/NotEepy"

cp Design/menubar-awake.svg Design/menubar-eepy.svg Design/mascot-eepy.svg "$RESOURCES/"
cp Design/app-icon.svg "$RESOURCES/mascot-awake.svg"

ICONSET="$ROOT/build/AppIcon.iconset"
rm -rf "$ICONSET" && mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  rsvg-convert -w $size -h $size Design/app-icon.svg -o "$ICONSET/icon_${size}x${size}.png"
  rsvg-convert -w $((size * 2)) -h $((size * 2)) Design/app-icon.svg -o "$ICONSET/icon_${size}x${size}@2x.png"
done
iconutil -c icns "$ICONSET" -o "$RESOURCES/AppIcon.icns"
rm -rf "$ICONSET"

cat > "$CONTENTS/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleExecutable</key><string>NotEepy</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundleIdentifier</key><string>dev.noteepy.NotEepy</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>not-eepy</string>
  <key>CFBundleDisplayName</key><string>not-eepy</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP"
echo "Built $APP"
