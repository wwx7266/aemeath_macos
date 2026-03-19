# Aemeath macOS 2.0

## Summary

Aemeath macOS 2.0 replaces the earlier Swift/Xcode prototype with the shipping Python + PySide6 + PyObjC desktop pet port.

## Included

- transparent desktop pet window with always-on-top behavior
- tray / menu bar controls and settings dialog
- drag, wander, rest, follow, click-through, opacity, and scale controls
- frontmost-window snap with input method window filtering
- unsigned `.app` and one-click install `.dmg`
- slimmer `py2app` bundle with unused Qt content removed

## Packaging

- App bundle: `Ameath.app`
- Disk image: `Ameath.dmg`
- Dock icon is hidden by design because the app runs as a menu bar / desktop agent (`LSUIElement=1`)

## Notes

- Snap behavior needs macOS Accessibility permission for best results.
- The release is unsigned, so macOS may require manual approval on first launch.
