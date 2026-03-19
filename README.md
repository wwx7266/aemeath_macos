# Aemeath macOS 2.0

Standalone macOS migration of `ameath-reference` using Python, `PySide6`, and `PyObjC`.

## Layout

- `src/ameath_core`: platform-agnostic behavior and config
- `src/ameath_ui`: Qt window, animation, tray, settings
- `src/ameath_platform_macos`: macOS bridge code
- `src/ameath_app`: application assembly and entry points

## Development

```bash
python3 -m pip install -e ".[dev]"
python3 -m pytest -q
```

## Run

```bash
PYTHONPATH=src python3 -m ameath_app.main
```

## Build macOS App

This project bundles into an unsigned macOS `.app` that runs without opening a terminal.

```bash
python3 -m venv .venv-pkg
. .venv-pkg/bin/activate
python -m pip install -U pip
python -m pip install PySide6 Pillow PyObjC-core PyObjC-framework-Cocoa PyObjC-framework-Quartz py2app==0.28.10 pytest
./scripts/build_app.sh
```

Build output:

```bash
dist/Ameath.app
```

The generated app is a menu bar / desktop agent app and does not show a Dock icon because its bundle sets `LSUIElement=1`.

The current bundle flow uses `py2app` plus a post-build trim step to remove unused Qt frameworks, tools, QML, WebEngine, and type stubs from the bundle.

## Build DMG

```bash
./scripts/build_dmg.sh
```

DMG output:

```bash
dist/Ameath.dmg
```

This DMG is unsigned and intended for local/dev distribution.

## Release 2.0

This repository now ships the Python/PySide6 macOS port as `Ameath.app` and `Ameath.dmg`. The 2.0 line includes:

- transparent always-on-top desktop pet window
- tray / menu bar controls and settings
- scale and opacity controls
- mouse follow, rest, wander, drag, click-through, and snap
- frontmost-window snapping with input method window filtering
- packaged `.app` and `.dmg` output with aggressive bundle slimming

## Resources

Phase-1 GIF resources are copied from the Windows reference into `resources/gifs`.

## Permissions

Window snap behavior is expected to need macOS Accessibility permission. The app should remain usable without it, but snap-related behavior will be limited until that permission is granted.

Real foreground-window snapping also requires running inside an active macOS desktop session. Headless or restricted sessions may return no frontmost window data even when the code path is available.
