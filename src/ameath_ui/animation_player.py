from __future__ import annotations

from pathlib import Path

from PySide6.QtCore import QObject


class AnimationPlayer(QObject):
    ACTION_MAP = {
        "move": "move.gif",
        "drag": "drag.gif",
        "screen": "screen1.gif",
        "follow": "move.gif",
        "wander": "move.gif",
        "rest": "idle2.gif",
        "idle": "idle1.gif",
    }

    def __init__(self, resources_dir: Path):
        super().__init__()
        self.resources_dir = Path(resources_dir)
        self.current_action = "idle"

    def resolve_action_path(self, action: str) -> Path:
        filename = self.ACTION_MAP.get(action, "idle1.gif")
        path = self.resources_dir / filename
        if path.exists():
            return path
        fallback = self.resources_dir / "idle1.gif"
        return fallback if fallback.exists() else path

    def set_action(self, action: str) -> Path:
        self.current_action = action
        return self.resolve_action_path(action)
