<p align="center">
  <img src="Design/mascot-eepy.svg" alt="not-eepy mascot, eyes closed and drooling over her coffee" width="200">
</p>

# not-eepy

A macOS menu bar app that keeps your Mac awake using `caffeinate`.

- **Timer**: stay awake for 5 to 30 minutes (5-minute steps) or a custom `hh:mm:ss` time.
- **Schedule**: no-eepy windows (start time, end time, days of the week) with a week overview. A window whose end is before its start runs past midnight.
- **Dingle**: a mouse jiggler that fires after you've been idle for the chosen interval (presets or custom `hh:mm:ss`, minimum 5 seconds). *Nudge* moves the cursor 1 px and back and needs Accessibility access; *Invisible* only tells macOS you're active.
- **Settings**: menu bar countdown on or off, keep the display on while awake (`caffeinate -d`), open at login.

While a timer or no-eepy window is active, the app runs `caffeinate -ims -w <app pid>` (add `d` when the display should stay on). The `-w` flag makes caffeinate exit if not-eepy quits.

## Install

### Download (recommended)

Download `not-eepy-<version>.zip` from [Releases](https://github.com/mcrolf/not-eepy/releases), unzip it, and move **not-eepy.app** to Applications. Releases are signed and notarized by Apple.

Downloads update themselves: not-eepy checks GitHub for a new release once a day and offers to install it, or choose **Check for Updates…** in the Settings tab. Updates are verified with the release's signing key before they install.

The nudge dingle needs Accessibility access: allow not-eepy under System Settings > Privacy & Security > Accessibility.

### Build from source

Requires macOS 14+, Xcode or the Command Line Tools, and `rsvg-convert` (`brew install librsvg`).

```sh
./scripts/build-app.sh   # builds build/not-eepy.app, ad hoc signed
open build/not-eepy.app
swift test               # core logic tests
```

Source builds are ad hoc signed and don't update themselves. macOS ties Accessibility access to the signature, so after a rebuild you may need to remove and re-add not-eepy in the Accessibility list.

## Releasing

```sh
./scripts/release.sh 1.1.0   # builds, notarizes, and publishes v1.1.0 with its appcast.xml
```

Releases need a Developer ID Application certificate, notarytool credentials in the keychain (profile `NOTARY_PROFILE`, default `llama-bar`), and the Sparkle update key stored under the keychain account `not-eepy`. Back that key up; installed copies only accept updates signed with it:

```sh
.build/artifacts/sparkle/Sparkle/bin/generate_keys --account not-eepy -x <file>
```

## Artwork

`Design/` holds the SVG sources: `app-icon.svg` (app icon and awake mascot), `mascot-eepy.svg`, and the `menubar-*.svg` template icons. The build script renders them into the app bundle.
