from __future__ import annotations

import sys
from pathlib import Path


def resource_root(explicit_base: Path | None = None) -> Path:
    if explicit_base is not None:
        return Path(explicit_base)

    meipass = getattr(sys, "_MEIPASS", None)
    if meipass:
        bundled = Path(str(meipass)) / "resources"
        if bundled.exists():
            return bundled

    source_resources = Path(__file__).resolve().parents[2] / "resources"
    if source_resources.exists():
        return source_resources

    try:
        from AppKit import NSBundle

        bundle_path = NSBundle.mainBundle().resourcePath()
        if bundle_path:
            path = Path(str(bundle_path))
            if path.exists():
                return path
    except Exception:
        pass

    return source_resources


def runtime_asset_root(explicit_base: Path | None = None) -> Path:
    root = resource_root(explicit_base)
    candidates = [
        root / "gifs",
        root / "resources" / "gifs",
        root / "resources",
        root,
    ]
    for candidate in candidates:
        if (candidate / "idle1.gif").exists() or (candidate / "tray_icon.png").exists():
            return candidate
    return root
