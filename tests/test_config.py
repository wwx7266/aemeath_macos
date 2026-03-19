from pathlib import Path

from ameath_core.config import load_config
from ameath_core.constants import DEFAULT_CONFIG


def test_load_config_returns_defaults_for_missing_file(tmp_path: Path):
    config = load_config(tmp_path / "config.json")

    assert config["follow_mouse"] is False
    assert config["click_through"] is False
    assert config["window_snap"] is True


def test_load_config_sanitizes_invalid_values(tmp_path: Path):
    path = tmp_path / "config.json"
    path.write_text('{"scale_index": 999, "display_priority": -1}', encoding="utf-8")

    config = load_config(path)

    assert config["scale_index"] == DEFAULT_CONFIG["scale_index"]
    assert config["display_priority"] == DEFAULT_CONFIG["display_priority"]
