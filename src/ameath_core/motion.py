from __future__ import annotations

import math
import random

from .models import MotionStep


def clamp_point(
    point: tuple[float, float],
    pet_size: tuple[float, float],
    bounds: tuple[float, float, float, float],
) -> tuple[float, float]:
    x, y = point
    pet_width, pet_height = pet_size
    min_x, min_y, max_x, max_y = bounds
    clamped_x = min(max(x, min_x), max_x - pet_width)
    clamped_y = min(max(y, min_y), max_y - pet_height)
    return (clamped_x, clamped_y)


def distance(a: tuple[float, float], b: tuple[float, float]) -> float:
    return math.hypot(b[0] - a[0], b[1] - a[1])


def step_toward_target(
    *,
    position: tuple[float, float],
    velocity: tuple[float, float],
    target: tuple[float, float],
    speed: float,
    inertia: float,
) -> MotionStep:
    dx = target[0] - position[0]
    dy = target[1] - position[1]
    magnitude = math.hypot(dx, dy) or 1.0
    desired_vx = (dx / magnitude) * speed
    desired_vy = (dy / magnitude) * speed
    next_vx = velocity[0] * inertia + desired_vx * (1.0 - inertia)
    next_vy = velocity[1] * inertia + desired_vy * (1.0 - inertia)
    next_x = position[0] + next_vx
    next_y = position[1] + next_vy
    return MotionStep(position=(next_x, next_y), velocity=(next_vx, next_vy))


def pick_random_target(
    bounds: tuple[float, float, float, float],
    pet_size: tuple[float, float],
) -> tuple[float, float]:
    min_x, min_y, max_x, max_y = bounds
    pet_width, pet_height = pet_size
    return (
        random.uniform(min_x, max_x - pet_width),
        random.uniform(min_y, max_y - pet_height),
    )
