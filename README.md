# not-eepy

A macOS menu bar app that keeps your Mac awake using `caffeinate`.

- **Timer**: stay awake for 5 to 30 minutes (5-minute steps) or a custom `hh:mm:ss` time.
- **Schedule**: no-eepy windows (start time, end time, days of the week) with a week overview. A window whose end is before its start runs past midnight.
- **Dingle**: a mouse jiggler that fires after you've been idle for the chosen interval (presets or custom `hh:mm:ss`, minimum 5 seconds). *Nudge* moves the cursor 1 px and back and needs Accessibility access; *Invisible* only tells macOS you're active.
- **Settings**: menu bar countdown on or off, keep the display on while awake (`caffeinate -d`), open at login.

While a timer or no-eepy window is active, the app runs `caffeinate -ims -w <app pid>` (add `d` when the display should stay on). The `-w` flag makes caffeinate exit if not-eepy quits.

## Build and run

Requires macOS 14+, Xcode or the Command Line Tools, and `rsvg-convert` (`brew install librsvg`).

```sh
./scripts/build-app.sh   # builds build/not-eepy.app
open build/not-eepy.app
swift test               # core logic tests
```

The app is ad-hoc signed. macOS ties Accessibility access to the signature, so after a rebuild you may need to remove and re-add not-eepy under System Settings > Privacy & Security > Accessibility for the nudge dingle.

## Artwork

`Design/` holds the SVG sources: `app-icon.svg` (app icon and awake mascot), `mascot-eepy.svg`, and the `menubar-*.svg` template icons. The build script renders them into the app bundle.
