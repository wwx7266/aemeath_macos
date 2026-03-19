from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from .constants import CONFIG_FILE, DEFAULT_CONFIG, SCALE_OPTIONS, TRANSPARENCY_OPTIONS


def _coerce_bool(value: Any, default: bool) -> bool:
    return value if isinstance(value, bool) else default


def _coerce_int(
    value: Any,
    default: int,
    *,
    min_value: int | None = None,
    max_value: int | None = None,
) -> int:
    try:
        parsed = int(value)
    except (TypeError, ValueError):
        return default

    if min_value is not None and parsed < min_value:
        return default
    if max_value is not None and parsed > max_value:
        return default
    return parsed


def _sanitize_config(config: Any) -> dict[str, Any]:
    if not isinstance(config, dict):
        return DEFAULT_CONFIG.copy()

    result = DEFAULT_CONFIG.copy()
    result["follow_mouse"] = _coerce_bool(
        config.get("follow_mouse"), DEFAULT_CONFIG["follow_mouse"]
    )
    result["click_through"] = _coerce_bool(
        config.get("click_through"), DEFAULT_CONFIG["click_through"]
    )
    result["window_snap"] = _coerce_bool(
        config.get("window_snap"), DEFAULT_CONFIG["window_snap"]
    )
    result["launch_at_login"] = _coerce_bool(
        config.get("launch_at_login"), DEFAULT_CONFIG["launch_at_login"]
    )
    result["scale_index"] = _coerce_int(
        config.get("scale_index"),
        DEFAULT_CONFIG["scale_index"],
        min_value=0,
        max_value=len(SCALE_OPTIONS) - 1,
    )
    result["transparency_index"] = _coerce_int(
        config.get("transparency_index"),
        DEFAULT_CONFIG["transparency_index"],
        min_value=0,
        max_value=len(TRANSPARENCY_OPTIONS) - 1,
    )
    result["display_priority"] = _coerce_int(
        config.get("display_priority"),
        DEFAULT_CONFIG["display_priority"],
        min_value=1,
        max_value=3,
    )
    return result


def load_config(path: Path | None = None) -> dict[str, Any]:
    target = path or CONFIG_FILE
    try:
        with target.open("r", encoding="utf-8") as handle:
            return _sanitize_config(json.load(handle))
    except (FileNotFoundError, json.JSONDecodeError, OSError):
        return DEFAULT_CONFIG.copy()


def save_config(config: dict[str, Any], path: Path | None = None) -> None:
    target = path or CONFIG_FILE
    target.parent.mkdir(parents=True, exist_ok=True)
    with target.open("w", encoding="utf-8") as handle:
        json.dump(_sanitize_config(config), handle, ensure_ascii=False, indent=2)
