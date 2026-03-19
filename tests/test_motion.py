from ameath_core.motion import clamp_point, step_toward_target


def test_clamp_point_keeps_pet_on_screen():
    clamped = clamp_point(
        point=(1500, -40),
        pet_size=(160, 160),
        bounds=(0, 0, 1440, 900),
    )

    assert clamped == (1280, 0)


def test_step_toward_target_moves_with_inertia():
    next_point = step_toward_target(
        position=(100.0, 100.0),
        velocity=(0.0, 0.0),
        target=(200.0, 100.0),
        speed=12.0,
        inertia=0.2,
    )

    assert next_point.position[0] > 100.0
    assert next_point.velocity[0] > 0.0
