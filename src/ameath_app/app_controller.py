from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

from ameath_core.motion import clamp_point, step_toward_target
from ameath_core.models import RuntimeInput


@dataclass
class AppController:
    engine: Any
    window: Any
    tray: Any
    platform: Any
    config: dict[str, Any]
    save_config: Any | None = None
    velocity: tuple[float, float] = field(default_factory=lambda: (0.0, 0.0))

    def tick(self) -> None:
        runtime = RuntimeInput(
            pet_position=self.window.get_position(),
            mouse_position=self.platform.get_mouse_position(),
            drag_active=self.window.is_drag_active(),
            follow_mouse_enabled=self.config.get("follow_mouse", False),
            snap_enabled=self.config.get("window_snap", True),
            foreground_window=self.platform.get_foreground_window(),
            dt=0.016,
            movement_bounds=self._get_movement_bounds(),
            pet_size=self._get_pet_size(),
        )
        output = self.engine.tick(runtime)
        next_position = self._advance_position(
            current_position=runtime.pet_position,
            target_position=output.target_position,
            action=output.animation_action,
            bounds=runtime.movement_bounds,
            pet_size=runtime.pet_size,
        )
        mover = getattr(self.window, "move_to", None)
        if callable(mover):
            mover(next_position)
        self.window.apply_behavior(output.animation_action, output.target_position)
        self.platform.set_click_through(self.config.get("click_through", False))
        self.tray.refresh(self.config)

    def toggle_follow_mouse(self) -> None:
        self.config["follow_mouse"] = not self.config.get("follow_mouse", False)
        self._persist()

    def toggle_click_through(self) -> None:
        self.config["click_through"] = not self.config.get("click_through", False)
        self.platform.set_click_through(self.config["click_through"])
        self._persist()

    def toggle_window_snap(self) -> None:
        self.config["window_snap"] = not self.config.get("window_snap", True)
        self._persist()

    def set_scale_index(self, index: int, *, persist: bool = True) -> None:
        self.config["scale_index"] = int(index)
        setter = getattr(self.window, "set_scale", None)
        if callable(setter):
            setter(int(index))
        if persist:
            self._persist()
        else:
            self.tray.refresh(self.config)

    def set_transparency_index(self, index: int, *, persist: bool = True) -> None:
        self.config["transparency_index"] = int(index)
        setter = getattr(self.window, "set_transparency", None)
        if callable(setter):
            setter(int(index))
        if persist:
            self._persist()
        else:
            self.tray.refresh(self.config)

    def _persist(self) -> None:
        if self.save_config is not None:
            self.save_config(dict(self.config))
        self.tray.refresh(self.config)

    def _get_movement_bounds(self):
        getter = getattr(self.platform, "get_movement_bounds", None)
        return getter() if callable(getter) else None

    def _get_pet_size(self):
        getter = getattr(self.window, "get_size", None)
        return getter() if callable(getter) else None

    def _advance_position(self, *, current_position, target_position, action, bounds, pet_size):
        if action == "screen":
            self.velocity = (0.0, 0.0)
            if bounds is not None and pet_size is not None:
                return clamp_point(target_position, pet_size, bounds)
            return target_position
        speed = 12.0 if action == "move" else 6.0
        inertia = 0.2 if action == "move" else 0.5
        step = step_toward_target(
            position=current_position,
            velocity=self.velocity,
            target=target_position,
            speed=speed,
            inertia=inertia,
        )
        self.velocity = step.velocity
        if bounds is not None and pet_size is not None:
            return clamp_point(step.position, pet_size, bounds)
        return step.position
