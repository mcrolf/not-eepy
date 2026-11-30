#!/bin/zsh
# Build the not-eepy menu bar app.
#
#   scripts/build-app.sh                    Write build/not-eepy.app, ad hoc signed, for local use.
#   scripts/build-app.sh --release <version>
#                                           Write dist/not-eepy-<version>.zip: Developer ID signed
#                                           and notarized, for GitHub releases, and dist/appcast.xml,
#                                           the Sparkle update feed that announces it.
#
# Needs Xcode (or the Command Line Tools) and rsvg-convert (brew install librsvg).
# Releases also need a Developer ID Application certificate (override with SIGNING_IDENTITY),
# notarytool credentials saved as the keychain profile NOTARY_PROFILE, and the Sparkle update
# signing key in the keychain (see UPDATE_KEY_ACCOUNT below).
set -euo pipefail

ROOT=${0:A:h:h}
APP_NAME="not-eepy"
PROCESS_NAME="NotEepy"
BUNDLE_ID="com.mcrolf.not-eepy"
# The same App Store Connect credentials Llama Bar releases with. Save new ones with:
#   xcrun notarytool store-credentials <name> --key <AuthKey.p8> --key-id <id> --issuer <issuer>
NOTARY_PROFILE="${NOTARY_PROFILE:-llama-bar}"
SPARKLE_TOOLS="$ROOT/.build/artifacts/sparkle/Sparkle/bin"
# Installed apps only accept updates signed by the private half of UPDATE_PUBLIC_KEY, which
# generate_keys stored in the login keychain under UPDATE_KEY_ACCOUNT. Losing that key strands
# every installed copy on its current version: back it up with
#   .build/artifacts/sparkle/Sparkle/bin/generate_keys --account not-eepy -x <file>
UPDATE_KEY_ACCOUNT=not-eepy
UPDATE_PUBLIC_KEY="QZtvqu54bg45pwQ3sBXOnZYq7yI7g5BcwymrL+7iTS8="
# Override only to test updates against a local server laid out like GitHub releases.
RELEASES_URL="${RELEASES_URL:-https://github.com/mcrolf/not-eepy/releases}"
# Always the newest release's copy, so the feed needs no hosting beyond GitHub releases.
FEED_URL="$RELEASES_URL/latest/download/appcast.xml"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

main() {
  command -v rsvg-convert >/dev/null || { echo "rsvg-convert not found: brew install librsvg" >&2; exit 1; }
  case "${1:-}" in
    --release) [[ -n "${2:-}" ]] || usage; package_release "$2" ;;
    "") build_local ;;
    *) usage ;;
  esac
}

usage() {
  echo "usage: scripts/build-app.sh [--release <version>]" >&2
  exit 2
}

build_local() {
  local staged app="$ROOT/build/$APP_NAME.app"
  staged="$(assemble_bundle "${VERSION:-1.0.0}")"
  sign_bundle "$staged" --sign -
  mkdir -p "$ROOT/build"
  rm -rf "$app"
  ditto "$staged" "$app"
  echo "Built $app"
}

package_release() {
  local version="$1" identity staged
  identity="$(signing_identity)"
  staged="$(assemble_bundle "$version")"
  enable_updates "$staged/Contents/Info.plist"
  sign_bundle "$staged" --options runtime --timestamp --sign "$identity"
  codesign --verify --deep --strict --verbose=2 "$staged"

  notarize "$staged"
  mkdir -p "$ROOT/dist"
  local archive="$ROOT/dist/$APP_NAME-$version.zip"
  rm -f "$archive"
  # Without extended attributes: ditto would store them as ._ files, which unzip tools other
  # than ditto extract as real files inside the signed bundle, and Gatekeeper rejects it.
  ditto -c -k --norsrc --noextattr --keepParent "$staged" "$archive"
  reject_appledouble_files "$archive"
  spctl --assess --type execute --verbose=2 "$staged"
  write_appcast "$archive" "$version"
  echo "Release: $archive and $ROOT/dist/appcast.xml"
}

# Prints the path of an unsigned bundle staged in $WORK. Build output goes to stderr so
# callers can capture the path.
assemble_bundle() {
  local version="$1" bundle="$WORK/$APP_NAME.app" bin_dir resources
  resources="$bundle/Contents/Resources"
  swift build -c release --package-path "$ROOT" --product "$PROCESS_NAME" >&2
  bin_dir="$(swift build -c release --package-path "$ROOT" --show-bin-path)"

  mkdir -p "$bundle/Contents/MacOS" "$resources" "$bundle/Contents/Frameworks"
  cp "$bin_dir/$PROCESS_NAME" "$bundle/Contents/MacOS/$PROCESS_NAME"
  ditto "$bin_dir/Sparkle.framework" "$bundle/Contents/Frameworks/Sparkle.framework"
  cp "$ROOT"/Design/menubar-awake.svg "$ROOT"/Design/menubar-eepy.svg "$ROOT"/Design/mascot-eepy.svg "$resources/"
  cp "$ROOT/Design/app-icon.svg" "$resources/mascot-awake.svg"
  build_icon "$resources/AppIcon.icns" >&2
  write_info_plist "$bundle/Contents/Info.plist" "$version"
  # SwiftPM's downloaded Sparkle carries com.apple.provenance, even on its symlinks (-s).
  xattr -crs "$bundle"
  echo "$bundle"
}

build_icon() {
  local icns="$1" iconset="$WORK/AppIcon.iconset" size
  mkdir -p "$iconset"
  for size in 16 32 128 256 512; do
    rsvg-convert -w $size -h $size "$ROOT/Design/app-icon.svg" -o "$iconset/icon_${size}x${size}.png"
    rsvg-convert -w $((size * 2)) -h $((size * 2)) "$ROOT/Design/app-icon.svg" -o "$iconset/icon_${size}x${size}@2x.png"
  done
  iconutil -c icns "$iconset" -o "$icns"
}

write_info_plist() {
  local plist="$1" version="$2"
  plutil -create xml1 "$plist"
  plutil -insert CFBundleIdentifier -string "$BUNDLE_ID" "$plist"
  plutil -insert CFBundleName -string "$APP_NAME" "$plist"
  plutil -insert CFBundleDisplayName -string "$APP_NAME" "$plist"
  plutil -insert CFBundleExecutable -string "$PROCESS_NAME" "$plist"
  plutil -insert CFBundlePackageType -string APPL "$plist"
  plutil -insert CFBundleShortVersionString -string "$version" "$plist"
  plutil -insert CFBundleVersion -string "$version" "$plist"
  plutil -insert CFBundleIconFile -string AppIcon "$plist"
  plutil -insert CFBundleDevelopmentRegion -string en "$plist"
  plutil -insert LSMinimumSystemVersion -string 14.0 "$plist"
  plutil -insert LSUIElement -bool true "$plist"
  plutil -insert NSHighResolutionCapable -bool true "$plist"
  plutil -lint "$plist" >/dev/null
}

# Only release builds get a feed; Updater.swift leaves updates off without one.
enable_updates() {
  local plist="$1"
  plutil -insert SUFeedURL -string "$FEED_URL" "$plist"
  plutil -insert SUPublicEDKey -string "$UPDATE_PUBLIC_KEY" "$plist"
  plutil -insert SUEnableAutomaticChecks -bool true "$plist"
}

# Nested code is signed before what contains it. Sparkle's Downloader service is
# sandboxed, so it keeps its entitlements.
sign_bundle() {
  local app="$1"; shift
  local sparkle_version="$app/Contents/Frameworks/Sparkle.framework/Versions/B"
  codesign --force "$@" "$sparkle_version/XPCServices/Installer.xpc"
  codesign --force "$@" --preserve-metadata=entitlements "$sparkle_version/XPCServices/Downloader.xpc"
  codesign --force "$@" "$sparkle_version/Autoupdate" "$sparkle_version/Updater.app"
  codesign --force "$@" "$app/Contents/Frameworks/Sparkle.framework"
  codesign --force "$@" "$app"
}

signing_identity() {
  if [[ -n "${SIGNING_IDENTITY:-}" ]]; then echo "$SIGNING_IDENTITY"; return; fi
  local identity
  identity="$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application: .*\)"/\1/p' | head -1)"
  [[ -n "$identity" ]] || { echo "No Developer ID Application certificate in the keychain." >&2; exit 1; }
  echo "$identity"
}

notarize() {
  local app="$1" submission="$WORK/notarize.zip"
  if ! xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1; then
    echo "No notarytool credentials named '$NOTARY_PROFILE'. Save them once with:" >&2
    echo "  xcrun notarytool store-credentials $NOTARY_PROFILE --key <AuthKey.p8> --key-id <key-id> --issuer <issuer-id>" >&2
    exit 1
  fi
  ditto -c -k --keepParent "$app" "$submission"
  xcrun notarytool submit "$submission" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$app"
}

reject_appledouble_files() {
  local archive="$1"
  if zipinfo -1 "$archive" | grep -q '\(^\|/\)\._'; then
    echo "$archive contains ._ files; Gatekeeper would reject the extracted app." >&2
    exit 1
  fi
}

# The feed lists only this release; older apps read it and update straight to it. It is
# generated in an empty folder because generate_appcast merges into an existing feed.
# generate_appcast also checks that the archive's SUPublicEDKey matches the keychain key.
write_appcast() {
  local archive="$1" version="$2" archives="$WORK/appcast"
  mkdir -p "$archives"
  cp "$archive" "$archives/"
  "$SPARKLE_TOOLS/generate_appcast" "$archives" \
    --account "$UPDATE_KEY_ACCOUNT" \
    --download-url-prefix "$RELEASES_URL/download/v$version/" \
    --link "$RELEASES_URL"
  cp "$archives/appcast.xml" "$ROOT/dist/appcast.xml"
}

main "$@"
