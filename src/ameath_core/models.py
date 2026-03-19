from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class MotionStep:
    position: tuple[float, float]
    velocity: tuple[float, float]


@dataclass(frozen=True)
class ForegroundWindow:
    frame: tuple[float, float, float, float]
    owner_name: str


@dataclass(frozen=True)
class RuntimeInput:
    pet_position: tuple[float, float]
    mouse_position: tuple[float, float]
    drag_active: bool
    snap_enabled: bool
    foreground_window: ForegroundWindow | None
    dt: float
    movement_bounds: tuple[float, float, float, float] | None = None
    pet_size: tuple[float, float] | None = None
    follow_mouse_enabled: bool = True


@dataclass(frozen=True)
class RuntimeOutput:
    state: str
    target_position: tuple[float, float]
    animation_action: str
