from __future__ import annotations

from pathlib import Path

CONFIG_DIR = Path.home() / ".ameath-macos-v2"
CONFIG_FILE = CONFIG_DIR / "config.json"

SCALE_OPTIONS = [0.6, 0.8, 1.0, 1.2, 1.4]
TRANSPARENCY_OPTIONS = [0.4, 0.6, 0.8, 1.0]

DEFAULT_CONFIG = {
    "follow_mouse": False,
    "click_through": False,
    "window_snap": True,
    "launch_at_login": False,
    "scale_index": 2,
    "transparency_index": 3,
    "display_priority": 1,
}
