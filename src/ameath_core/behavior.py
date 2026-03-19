from __future__ import annotations

from dataclasses import dataclass
import random

from .motion import distance, pick_random_target
from .models import RuntimeInput, RuntimeOutput


@dataclass
class BehaviorEngine:
    follow_distance: float = 180.0
    curious_distance: float = 60.0
    rest_distance: float = 20.0
    rest_chance: float = 0.6
    rest_duration: float = 1.5
    wander_interval: float = 5.0
    random_values: list[float] | None = None
    target_points: list[tuple[float, float]] | None = None
    current_state: str = "wander"
    current_target: tuple[float, float] | None = None
    rest_timer: float = 0.0
    wander_timer: float = 0.0

    def tick(self, runtime: RuntimeInput) -> RuntimeOutput:
        if runtime.drag_active:
            self.current_state = "drag"
            return RuntimeOutput(
                state="drag",
                target_position=runtime.pet_position,
                animation_action="drag",
            )

        if runtime.snap_enabled and runtime.foreground_window is not None:
            frame = runtime.foreground_window.frame
            if frame[2] > 0.0 and frame[3] > 0.0:
                self.current_state = "snap"
                pet_width = runtime.pet_size[0] if runtime.pet_size is not None else 220.0
                pet_height = runtime.pet_size[1] if runtime.pet_size is not None else 220.0
                snap_target = (
                    frame[0] + frame[2] - pet_width,
                    max(0.0, frame[1] - pet_height),
                )
                return RuntimeOutput(
                    state="snap",
                    target_position=snap_target,
                    animation_action="screen",
                )

        if self.current_state == "rest":
            self.rest_timer -= runtime.dt
            if self.rest_timer > 0.0:
                return RuntimeOutput(
                    state="rest",
                    target_position=runtime.pet_position,
                    animation_action="idle",
                )
            self.current_state = "wander"
            self.current_target = self._next_target(runtime)
            self.wander_timer = self.wander_interval

        mouse_distance = distance(runtime.pet_position, runtime.mouse_position)
        if runtime.follow_mouse_enabled and mouse_distance >= self.follow_distance:
            self.current_state = "follow"
            self.current_target = runtime.mouse_position
            return RuntimeOutput(
                state="follow",
                target_position=runtime.mouse_position,
                animation_action="move",
            )
        if runtime.follow_mouse_enabled and mouse_distance <= self.curious_distance:
            self.current_state = "curious"
            self.current_target = runtime.mouse_position
            return RuntimeOutput(
                state="curious",
                target_position=runtime.mouse_position,
                animation_action="idle",
            )

        if self.current_target is None:
            self.current_target = self._next_target(runtime)
            self.wander_timer = self.wander_interval

        self.current_state = "wander"
        self.wander_timer -= runtime.dt

        if distance(runtime.pet_position, self.current_target) <= self.rest_distance:
            if self._next_random() < self.rest_chance:
                self.current_state = "rest"
                self.rest_timer = self.rest_duration
                return RuntimeOutput(
                    state="rest",
                    target_position=runtime.pet_position,
                    animation_action="idle",
                )
            self.current_target = self._next_target(runtime)
            self.wander_timer = self.wander_interval

        if self.wander_timer <= 0.0:
            self.current_target = self._next_target(runtime)
            self.wander_timer = self.wander_interval

        return RuntimeOutput(
            state="wander",
            target_position=self.current_target,
            animation_action="move",
        )

    def _next_random(self) -> float:
        if self.random_values:
            return self.random_values.pop(0)
        return random.random()

    def _next_target(self, runtime: RuntimeInput) -> tuple[float, float]:
        if self.target_points:
            return self.target_points.pop(0)
        if runtime.movement_bounds is not None and runtime.pet_size is not None:
            return pick_random_target(runtime.movement_bounds, runtime.pet_size)
        return runtime.pet_position
